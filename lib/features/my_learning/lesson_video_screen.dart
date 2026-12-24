import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'models/course_lesson.dart';
import 'models/enrolled_course.dart';
import 'provider/my_courses_provider.dart';

/// Plays a lesson's video — either straight from [lesson.videoUrl] when the
/// backend already provides one, or by resolving [lesson.videoId] against
/// the video-url endpoint first. Lessons with neither fall back to a "not
/// available" state, since there's no way to play them. Reports completion
/// to the backend automatically: exact end-of-video for the direct player,
/// and — for the embed player — by listening to the underlying HTML5
/// `<video>` element's own play/pause/timeupdate/ended events (injected via
/// JS), so watch time only advances while actually playing and completion
/// fires on the real end, not an estimate. Falls back to an elapsed-time
/// estimate only if that element is never found.
class LessonVideoScreen extends ConsumerStatefulWidget {
  const LessonVideoScreen({
    super.key,
    required this.lesson,
    required this.enrolled,
  });

  final CourseLesson lesson;
  final EnrolledCourse enrolled;

  String get courseId => enrolled.course.id ?? '';

  @override
  ConsumerState<LessonVideoScreen> createState() => _LessonVideoScreenState();
}

enum _PlaybackState { resolving, loading, ready, unavailable, failed }

/// The resolved URL is either a direct media file (played with
/// [VideoPlayerController]) or a Bunny Stream iframe embed page — a full
/// HTML player, not raw video bytes — which only a [WebViewController] can
/// render.
enum _PlayerKind { direct, embed }

class _LessonVideoScreenState extends ConsumerState<LessonVideoScreen> {
  VideoPlayerController? _controller;
  WebViewController? _webViewController;
  _PlayerKind _kind = _PlayerKind.direct;
  _PlaybackState _state = _PlaybackState.loading;
  String _errorMessage = "Couldn't load this video. Please try again later.";
  bool _controlsVisible = true;
  bool _reporting = false;
  bool _reported = false;
  Timer? _heartbeatTimer;
  final Stopwatch _watchStopwatch = Stopwatch();

  // Populated from real `<video>` element events in the embed player, once
  // found — takes over from the elapsed-time estimate everywhere below.
  bool _embedVideoFound = false;
  bool _embedIsPlaying = false;
  double _embedCurrentTime = 0;
  double _embedDuration = 0;

  static bool _isEmbedUrl(String url) =>
      url.contains('mediadelivery.net') || url.contains('/embed/');

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final directUrl = widget.lesson.videoUrl;
    if (directUrl != null && directUrl.isNotEmpty) {
      await _initVideo(directUrl);
      return;
    }

    final videoId = widget.lesson.videoId;
    if (videoId == null || videoId.isEmpty || widget.courseId.isEmpty) {
      setState(() => _state = _PlaybackState.unavailable);
      return;
    }

    setState(() => _state = _PlaybackState.resolving);
    try {
      final url = await ref
          .read(lessonVideoApiProvider)
          .fetchVideoUrl(courseId: widget.courseId, videoId: videoId);
      if (!mounted) return;
      await _initVideo(url);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _PlaybackState.failed;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = _PlaybackState.failed);
    }
  }

  Future<void> _initVideo(String url) async {
    if (_isEmbedUrl(url)) {
      setState(() {
        _kind = _PlayerKind.embed;
        _state = _PlaybackState.loading;
      });
      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(AppColors.black)
        ..addJavaScriptChannel('VideoEvents', onMessageReceived: (m) => _onEmbedVideoEvent(m.message))
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (!mounted) return;
              setState(() => _state = _PlaybackState.ready);
              _injectVideoEventListener();
              _startHeartbeat();
            },
            // The embed page loads its own sub-resources (poster thumbnail,
            // analytics pings, ad scripts) that can fail independently of
            // the video itself — a CORS-blocked poster or a dropped
            // analytics ping isn't a reason to show a fatal error. Only a
            // failure of the main document, and only before playback has
            // already started, means the video genuinely didn't load.
            onWebResourceError: (error) {
              if (!mounted) return;
              if (_state == _PlaybackState.ready) return;
              if (error.isForMainFrame != true) return;
              setState(() => _state = _PlaybackState.failed);
            },
          ),
        )
        ..loadRequest(Uri.parse(url));
      return;
    }

    setState(() {
      _kind = _PlayerKind.direct;
      _state = _PlaybackState.loading;
    });
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() => _state = _PlaybackState.ready);
      controller.addListener(_onDirectVideoTick);
      _startHeartbeat();
      await controller.play();
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = _PlaybackState.failed);
    }
  }

  /// Polls the loaded embed page for its underlying `<video>` element (the
  /// player library renders it asynchronously, so it's not present right at
  /// `onPageFinished`) and wires up standard HTML5 media events, forwarded
  /// to Dart via the `VideoEvents` JS channel. Gives up quietly after 10s if
  /// no `<video>` element ever appears — callers just keep using the
  /// elapsed-time fallback in that case.
  Future<void> _injectVideoEventListener() async {
    const script = '''
      (function() {
        var attempts = 0;
        var timer = setInterval(function() {
          var video = document.querySelector('video');
          attempts++;
          if (video) {
            clearInterval(timer);
            video.addEventListener('play', function() {
              VideoEvents.postMessage(JSON.stringify({event: 'play'}));
            });
            video.addEventListener('pause', function() {
              VideoEvents.postMessage(JSON.stringify({event: 'pause'}));
            });
            video.addEventListener('ended', function() {
              VideoEvents.postMessage(JSON.stringify({event: 'ended'}));
            });
            video.addEventListener('timeupdate', function() {
              VideoEvents.postMessage(JSON.stringify({
                event: 'timeupdate',
                currentTime: video.currentTime,
                duration: video.duration || 0
              }));
            });
          } else if (attempts > 20) {
            clearInterval(timer);
          }
        }, 500);
      })();
    ''';
    try {
      await _webViewController?.runJavaScript(script);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to inject embed video event listener: $e');
    }
  }

  void _onEmbedVideoEvent(String raw) {
    final Map<String, dynamic> data;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    _embedVideoFound = true;
    switch (data['event']) {
      case 'play':
        _embedIsPlaying = true;
      case 'pause':
        _embedIsPlaying = false;
      case 'timeupdate':
        _embedCurrentTime = (data['currentTime'] as num?)?.toDouble() ?? _embedCurrentTime;
        _embedDuration = (data['duration'] as num?)?.toDouble() ?? _embedDuration;
      case 'ended':
        _embedIsPlaying = false;
        if (!_reported) _reportProgress();
    }
  }

  /// Starts the recurring "still watching" signal — fires immediately, then
  /// every 15s until the lesson is marked complete or the screen closes.
  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _watchStopwatch
      ..reset()
      ..start();
    _onHeartbeatTick();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (_) => _onHeartbeatTick());
  }

  void _onHeartbeatTick() {
    if (_kind == _PlayerKind.direct) {
      _markInProgress();
      _reportVideoProgress();
      return;
    }

    // Once the real <video> element's play/pause state is known, skip the
    // call entirely while paused — no point re-reporting an unchanged
    // watched value every 15s, and it matches "only count while playing".
    if (_embedVideoFound && !_embedIsPlaying) return;
    _markInProgress();

    // Completion is driven by the real element's own 'ended' event (see
    // _onEmbedVideoEvent) once found — only fall back to an elapsed-time
    // estimate if that element was never found at all. Lessons with no
    // estimate never auto-complete this way.
    if (_embedVideoFound) return;
    final estimatedTime = widget.lesson.estimatedTime;
    if (!_reported && estimatedTime > 0 && _watchStopwatch.elapsed.inSeconds >= estimatedTime) {
      _reportProgress();
    }
  }

  /// Fire-and-forget "the student is watching this lesson" signal, with a
  /// watched/total figure. Direct player: real playback position/duration.
  /// Embed player: the real `<video>` element's own currentTime/duration
  /// once its events are flowing (so this naturally stops advancing while
  /// paused — no explicit gating needed), falling back to wall-clock time
  /// elapsed against the lesson's estimated length only until that element
  /// is found.
  Future<void> _markInProgress() async {
    final courseId = widget.courseId;
    final lessonId = widget.lesson.id;
    if (courseId.isEmpty || lessonId.isEmpty) return;

    final int watchedSeconds;
    final int totalSeconds;
    final controllerValue = _controller?.value;
    if (_kind == _PlayerKind.direct && controllerValue != null && controllerValue.isInitialized) {
      watchedSeconds = controllerValue.position.inSeconds;
      totalSeconds = controllerValue.duration.inSeconds;
    } else if (_embedVideoFound) {
      watchedSeconds = _embedCurrentTime.round();
      totalSeconds = _embedDuration > 0 ? _embedDuration.round() : widget.lesson.estimatedTime;
    } else {
      watchedSeconds = _watchStopwatch.elapsed.inSeconds;
      totalSeconds = widget.lesson.estimatedTime;
    }

    try {
      await ref.read(lessonProgressApiProvider).markInProgress(
            courseId: courseId,
            lessonId: lessonId,
            watchedSeconds: watchedSeconds,
            totalSeconds: totalSeconds,
          );
    } catch (e) {
      if (kDebugMode) debugPrint('LessonProgressApi.markInProgress failed: $e');
    }
  }

  /// Direct-file playback only — reports actual watch position/duration.
  Future<void> _reportVideoProgress() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || !controller.value.isPlaying) return;
    final courseId = widget.courseId;
    final lessonId = widget.lesson.id;
    if (courseId.isEmpty || lessonId.isEmpty) return;
    try {
      await ref.read(lessonProgressApiProvider).reportVideoProgress(
            courseId: courseId,
            lessonId: lessonId,
            watchedSeconds: controller.value.position.inSeconds,
            totalSeconds: controller.value.duration.inSeconds,
          );
    } catch (e) {
      if (kDebugMode) debugPrint('LessonProgressApi.reportVideoProgress failed: $e');
    }
  }

  /// Reports completion automatically once a direct-file video reaches its
  /// end.
  void _onDirectVideoTick() {
    if (_reported) return;
    final value = _controller?.value;
    if (value == null || !value.isInitialized) return;
    final duration = value.duration;
    if (duration.inMilliseconds <= 0) return;
    if (value.position.inMilliseconds >= duration.inMilliseconds - 500) {
      _reportProgress();
    }
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _watchStopwatch.stop();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _reportProgress() async {
    if (_reporting || _reported) return;
    final courseId = widget.courseId;
    final lessonId = widget.lesson.id;
    if (courseId.isEmpty || lessonId.isEmpty) return;

    setState(() => _reporting = true);
    _heartbeatTimer?.cancel();

    try {
      await ref.read(lessonProgressApiProvider).markComplete(courseId: courseId, lessonId: lessonId);
      ref.invalidate(myCoursesProvider);
      if (!mounted) return;
      setState(() {
        _reporting = false;
        _reported = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Progress saved.')));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _reporting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _reporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save progress. Please try again.")),
      );
    }
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    setState(() {
      if (controller.value.isPlaying) {
        controller.pause();
      } else {
        controller.play();
      }
      _controlsVisible = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        iconTheme: const IconThemeData(color: AppColors.white),
        title: Text(
          widget.lesson.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.h3.copyWith(color: AppColors.white),
        ),
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_state == _PlaybackState.unavailable) {
      return Center(
        child: _message(
          context,
          icon: Icons.videocam_off_outlined,
          text: "This lesson's video hasn't been uploaded yet.",
        ),
      );
    }
    if (_state == _PlaybackState.failed) {
      return Center(
        child: _message(context, icon: Icons.error_outline, text: _errorMessage),
      );
    }
    if (_kind == _PlayerKind.embed && _webViewController != null) {
      return Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          WebViewWidget(controller: _webViewController!),
          if (_state != _PlaybackState.ready)
            const Center(child: CircularProgressIndicator(color: AppColors.white)),
        ],
      );
    }
    if (_state == _PlaybackState.ready && _controller != null) {
      return Center(child: _player(context));
    }
    return const Center(child: CircularProgressIndicator(color: AppColors.white));
  }

  Widget _message(BuildContext context, {required IconData icon, required String text}) {
    return Padding(
      padding: EdgeInsets.all(context.scale(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: context.scale(64), color: AppColors.white),
          SizedBox(height: context.scale(16)),
          Text(text, textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: AppColors.white)),
        ],
      ),
    );
  }

  Widget _player(BuildContext context) {
    final controller = _controller!;
    return GestureDetector(
      onTap: () => setState(() => _controlsVisible = !_controlsVisible),
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller),
            if (_controlsVisible)
              IconButton(
                iconSize: context.scale(64),
                color: AppColors.white,
                icon: Icon(controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle),
                onPressed: _togglePlayback,
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: AppColors.primary,
                  bufferedColor: AppColors.midGray,
                  backgroundColor: AppColors.darkGray,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Plays a course's preview video. A tap pauses or resumes it.
class CoursePreviewScreen extends StatefulWidget {
  const CoursePreviewScreen({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<CoursePreviewScreen> createState() => _CoursePreviewScreenState();
}

class _CoursePreviewScreenState extends State<CoursePreviewScreen> {
  late final _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      setState(() {});
      await _controller.play();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: AppColors.white),
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.h3.copyWith(color: AppColors.white),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: _failed
              ? Text(
                  "Couldn't load this video. Please try again later.",
                  style: AppTextStyles.body.copyWith(color: AppColors.white),
                )
              : ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (context, video, _) => !video.isInitialized
                      ? const CircularProgressIndicator(color: AppColors.white)
                      : GestureDetector(
                          onTap: video.isPlaying ? _controller.pause : _controller.play,
                          child: AspectRatio(
                            aspectRatio: video.aspectRatio,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                VideoPlayer(_controller),
                                if (!video.isPlaying)
                                  const Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: AppColors.white,
                                    size: 64,
                                  ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: VideoProgressIndicator(_controller, allowScrubbing: true),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
        ),
      ),
    );
  }
}

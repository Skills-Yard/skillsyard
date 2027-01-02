import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_storage_service.dart';
import '../data/lesson_activity_api.dart';
import '../models/learning_activity.dart';
import 'my_courses_provider.dart';

/// The time now; tests set their own.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final lessonActivityApiProvider = Provider<LessonActivityApi>((ref) => const LessonActivityApi());

/// Time watched in this app, kept on the phone. The backend's own records are
/// not enough: its progress queries have been seen to leave lessons out.
class WatchLog extends AsyncNotifier<Map<DateTime, int>> {
  /// Older days are dropped.
  static const _keptDays = 400;

  @override
  Future<Map<DateTime, int>> build() async {
    final saved = await SecureStorageService.readWatchLog();
    return {for (final MapEntry(:key, :value) in saved.entries) DateTime.parse(key): value};
  }

  Future<void> add(int seconds) async {
    final now = ref.read(clockProvider)();
    final today = LearningActivity.dayOf(now);
    final oldest = DateTime(now.year, now.month, now.day - _keptDays);
    final log = {
      for (final MapEntry(:key, :value) in (await future).entries)
        if (!key.isBefore(oldest)) key: value,
    };
    log[today] = (log[today] ?? 0) + seconds;
    state = AsyncData(log);
    await SecureStorageService.saveWatchLog({
      for (final MapEntry(:key, :value) in log.entries) key.toIso8601String(): value,
    });
  }
}

final watchLogProvider = AsyncNotifierProvider<WatchLog, Map<DateTime, int>>(WatchLog.new);

/// The backend's records; empty when it has none or can't be reached.
final _recordedActivityProvider = FutureProvider<LearningActivity>((ref) async {
  // Loaded again whenever the courses are: on login and after a lesson.
  ref.watch(myCoursesProvider.future).ignore();
  final api = ref.watch(lessonActivityApiProvider);
  if (await SecureStorageService.readAccessToken() == null) return const LearningActivity();
  try {
    return await api.fetch();
  } catch (_) {
    return const LearningActivity();
  }
});

/// All of the user's learning: what the backend knows, and what this phone does.
final learningActivityProvider = FutureProvider<LearningActivity>((ref) async {
  final recorded = ref.watch(_recordedActivityProvider.future);
  final log = await ref.watch(watchLogProvider.future);
  return (await recorded).merge(LearningActivity(days: log.keys.toSet(), watched: log));
});

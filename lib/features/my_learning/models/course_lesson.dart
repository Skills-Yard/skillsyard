enum LessonType { video, quiz, reading, codingQuiz, assignment, unknown }

class CourseLesson {
  const CourseLesson({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.isLocked,
    required this.isCompleted,
    required this.isFree,
    required this.estimatedTime,
    this.videoId,
    this.videoUrl,
  });

  factory CourseLesson.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as Map<String, dynamic>?;
    return CourseLesson(
      id: (json['_id'] ?? json['id']) as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      type: _parseType(json['type'] as String?),
      isLocked: status?['isLocked'] as bool? ?? false,
      isCompleted: status?['isCompleted'] as bool? ?? false,
      isFree: status?['isFree'] as bool? ?? false,
      estimatedTime: (json['estimatedTime'] as num?)?.toInt() ?? 0,
      videoId: json['videoId'] as String?,
      // Some lessons carry a direct, ready-to-play URL; others only have an
      // opaque videoId with no resolvable URL yet — treated the same as "no
      // video available" until the backend gives us a resolution mechanism.
      videoUrl: json['videoUrl'] as String?,
    );
  }

  static LessonType _parseType(String? raw) {
    switch (raw) {
      case 'VIDEO':
        return LessonType.video;
      case 'QUIZ':
        return LessonType.quiz;
      case 'READING':
        return LessonType.reading;
      case 'CODING_QUIZ':
        return LessonType.codingQuiz;
      case 'ASSIGNMENT':
        return LessonType.assignment;
      default:
        return LessonType.unknown;
    }
  }

  final String id;
  final String title;
  final String description;
  final LessonType type;
  final bool isLocked;
  final bool isCompleted;
  final bool isFree;
  final int estimatedTime;
  final String? videoId;
  final String? videoUrl;
}

class CourseModule {
  const CourseModule({
    required this.id,
    required this.title,
    required this.description,
    required this.lessons,
  });

  factory CourseModule.fromJson(Map<String, dynamic> json) {
    final lessons = (json['lessons'] as List<dynamic>? ?? [])
        .map((e) => CourseLesson.fromJson(e as Map<String, dynamic>))
        .toList();
    return CourseModule(
      id: (json['_id'] ?? json['id']) as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      lessons: lessons,
    );
  }

  final String id;
  final String title;
  final String description;
  final List<CourseLesson> lessons;
}

class CourseMilestone {
  const CourseMilestone({
    required this.id,
    required this.title,
    required this.description,
    required this.modules,
  });

  factory CourseMilestone.fromJson(Map<String, dynamic> json) {
    final modules = (json['modules'] as List<dynamic>? ?? [])
        .map((e) => CourseModule.fromJson(e as Map<String, dynamic>))
        .toList();
    return CourseMilestone(
      id: (json['_id'] ?? json['id']) as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      modules: modules,
    );
  }

  final String id;
  final String title;
  final String description;
  final List<CourseModule> modules;
}

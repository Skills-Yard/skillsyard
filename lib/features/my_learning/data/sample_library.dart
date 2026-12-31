import '../../home/models/course.dart';
import '../learning_images.dart';
import '../models/enrolled_course.dart';
import '../models/learning_library.dart';

/// Dummy courses, as in the design, for a user who isn't signed in. A signed-in
/// user only ever sees their own.
final sampleLibrary = LearningLibrary(
  current: _course('Data Science & Analytics', '', lessons: 2, percent: 25),
  courses: [
    _course('Python for beginners', LearningImages.code, lessons: 4, percent: 25),
    _course('Python for beginners', LearningImages.python, lessons: 4, percent: 25),
    _course('Python for beginners', LearningImages.game, lessons: 4, percent: 25),
    _course('Digital Marketing', LearningImages.marketing, lessons: 8, percent: 100),
    _course('Introduction to AI', LearningImages.ai, lessons: 8, percent: 100),
  ],
);

EnrolledCourse _course(
  String title,
  String image, {
  required int lessons,
  required double percent,
}) => EnrolledCourse(
  course: Course(
    title: title,
    instructor: 'SkillsYard Instructor',
    rating: 0,
    reviewCount: 0,
    image: image,
  ),
  completionPercentage: percent,
  lessonsCompleted: lessons,
  totalLessons: 8,
  enrollmentStatus: '',
  milestones: const [],
  estimatedCompletionDate: null,
);

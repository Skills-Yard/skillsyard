import '../../home/models/course.dart';
import 'remote_course_detail.dart';

class CurriculumLecture {
  const CurriculumLecture({required this.title, required this.duration});

  final String title;
  final String duration;
}

class CurriculumSection {
  const CurriculumSection({required this.title, required this.lectures});

  final String title;
  final List<CurriculumLecture> lectures;

  String get subtitle => '${lectures.length} lectures';
}

class CourseReview {
  const CourseReview({
    required this.name,
    required this.rating,
    required this.timeAgo,
    required this.comment,
    this.instructorReply,
    this.replyTimeAgo,
  });

  final String name;
  final double rating;
  final String timeAgo;
  final String comment;
  final String? instructorReply;
  final String? replyTimeAgo;
}

/// Generic, presentation-only filler content for a course detail page —
/// derived deterministically from the [Course] so every course card leads
/// to a fully populated detail screen without needing bespoke data.
class CourseDetailContent {
  CourseDetailContent(this.course, {this.remote});

  final Course course;

  /// Real data fetched via `getCourseBySlug`, when available. Only fields
  /// with a clear existing home in the UI (description, learning outcomes,
  /// level/duration, curriculum) override the generated filler below — everything else
  /// (instructor bio, reviews) has no real backend
  /// equivalent yet, so it stays static.
  final RemoteCourseDetail? remote;

  List<String> get learningOutcomes {
    if (remote != null && remote!.learnings.isNotEmpty) return remote!.learnings;
    return [
      'Understand the core principles and best practices',
      'Build a real, portfolio-ready project step by step',
      'Use industry-standard tools with confidence',
      'Apply a structured workflow to plan and execute work',
      'Communicate your work clearly to stakeholders and teams',
      'Avoid common beginner mistakes and work more efficiently',
    ];
  }

  /// The real milestones, one section each, when the course has them.
  List<CurriculumSection> get curriculum {
    final milestones = remote?.milestones ?? const [];
    if (milestones.isEmpty) return _fillerCurriculum;
    return [
      for (final milestone in milestones)
        CurriculumSection(
          title: milestone.title,
          lectures: [
            for (final module in milestone.modules)
              for (final lesson in module.lessons)
                CurriculumLecture(title: lesson.title, duration: ''),
          ],
        ),
    ];
  }

  static const List<CurriculumSection> _fillerCurriculum = [
        CurriculumSection(
          title: 'Getting Started',
          lectures: [
            CurriculumLecture(title: 'Welcome & course overview', duration: '3min'),
            CurriculumLecture(title: 'Setting up your tools', duration: '7min'),
            CurriculumLecture(title: 'How this course is structured', duration: '8min'),
          ],
        ),
        CurriculumSection(
          title: 'Foundations',
          lectures: [
            CurriculumLecture(title: 'Core concepts you need to know', duration: '10min'),
            CurriculumLecture(title: 'Working through your first exercise', duration: '9min'),
            CurriculumLecture(title: 'Common mistakes to avoid', duration: '6min'),
            CurriculumLecture(title: 'Recap & key takeaways', duration: '7min'),
          ],
        ),
        CurriculumSection(
          title: 'Practical Project',
          lectures: [
            CurriculumLecture(title: 'Planning your project', duration: '8min'),
            CurriculumLecture(title: 'Building the first draft', duration: '12min'),
            CurriculumLecture(title: 'Refining and iterating', duration: '10min'),
            CurriculumLecture(title: 'Getting feedback', duration: '7min'),
            CurriculumLecture(title: 'Finishing touches', duration: '8min'),
          ],
        ),
        CurriculumSection(
          title: 'Advanced Techniques',
          lectures: [
            CurriculumLecture(title: 'Leveling up your workflow', duration: '9min'),
            CurriculumLecture(title: 'Advanced tips from the field', duration: '11min'),
            CurriculumLecture(title: 'Troubleshooting common issues', duration: '9min'),
            CurriculumLecture(title: 'Case study walkthrough', duration: '9min'),
          ],
        ),
        CurriculumSection(
          title: 'Tips & Tricks',
          lectures: [
            CurriculumLecture(title: 'Shortcuts that save real time', duration: '6min'),
            CurriculumLecture(title: 'Working faster without cutting corners', duration: '8min'),
          ],
        ),
        CurriculumSection(
          title: 'Real-World Case Studies',
          lectures: [
            CurriculumLecture(title: 'Breaking down a finished project', duration: '10min'),
            CurriculumLecture(title: 'What separates good from great', duration: '9min'),
            CurriculumLecture(title: 'Applying it to your own work', duration: '8min'),
          ],
        ),
        CurriculumSection(
          title: 'Bonus Resources',
          lectures: [
            CurriculumLecture(title: 'Cheat sheets & templates', duration: '4min'),
            CurriculumLecture(title: 'Where to go next', duration: '5min'),
          ],
        ),
        CurriculumSection(
          title: 'Wrap-up & Certification',
          lectures: [
            CurriculumLecture(title: 'Final review', duration: '5min'),
            CurriculumLecture(title: 'Next steps & certificate', duration: '7min'),
          ],
        ),
      ];

  int get totalLectures => curriculum.fold(0, (sum, s) => sum + s.lectures.length);

  int get _totalMinutes => curriculum
      .expand((s) => s.lectures)
      .fold(0, (sum, l) => sum + (int.tryParse(l.duration.replaceAll('min', '')) ?? 0));

  /// Empty when no lecture has a known length.
  String get totalDurationLabel {
    if (_totalMinutes == 0) return '';
    final hours = _totalMinutes ~/ 60;
    final minutes = _totalMinutes % 60;
    if (hours == 0) return '${minutes}m total length';
    return '${hours}h ${minutes}m total length';
  }

  List<String> get requirements => const [
        'No prior experience needed — we start from the basics.',
        'A computer with internet access.',
        'Willingness to practice and complete hands-on exercises.',
      ];

  String get description {
    if (remote?.description != null && remote!.description!.trim().isNotEmpty) {
      return remote!.description!;
    }
    return "Hi, I'm ${course.instructor} — welcome to ${course.title}! Together, "
        "we'll go step by step from the fundamentals to real, practical skills "
        "you can use right away, through hands-on projects and clear, "
        "structured lessons.";
  }

  /// Level + duration when real, else the old static placeholder line.
  String get heroSubtitle {
    if (remote != null && remote!.level.isNotEmpty) {
      final level = remote!.level[0] + remote!.level.substring(1).toLowerCase();
      final months = remote!.duration;
      return '$level · $months month${months == 1 ? '' : 's'}';
    }
    return 'Last updated 9/2026 · English';
  }

  int get studentCount => course.reviewCount * 5;

  int get instructorCourseCount => instructorCourses.length;

  String get instructorTitle => 'SkillsYard Instructor';

  String get instructorBio =>
      "Sharing is who I am, and teaching is where I'm at my best — I've been "
      'on both sides of the classroom, and getting to deliver useful, '
      'practical training is my way of staying part of the community. I '
      'focus on hands-on projects over theory, so you walk away able to '
      'actually do the thing, not just recognise it.';

  /// The instructor's other courses — reuses the shared catalog, excluding
  /// this course itself.
  List<Course> get instructorCourses =>
      [...designCourses, ...businessCourses].where((c) => c.title != course.title).toList();

  List<CourseReview> get reviews => [
        CourseReview(
          name: 'ThankGod Awamba',
          rating: 4,
          timeAgo: '4 days ago',
          comment: 'It was a great experience. The videos were easy to understand and implement.',
          instructorReply: 'Good to hear, thanks! Let us know if you have any questions.',
          replyTimeAgo: '3 days ago',
        ),
        CourseReview(
          name: 'Tanishq Panchal',
          rating: 5,
          timeAgo: 'a week ago',
          comment: 'Clear, well-paced, and exactly what I needed to get started.',
          instructorReply: 'Thanks for the great review — glad it all went well for you!',
          replyTimeAgo: '6 days ago',
        ),
        CourseReview(
          name: 'Bhupesh Mehul',
          rating: 4.5,
          timeAgo: '2 weeks ago',
          comment: 'Great explanations throughout — the project sections were the most useful part.',
        ),
        CourseReview(
          name: 'Loves Werthen',
          rating: 5,
          timeAgo: 'a month ago',
          comment: '${course.instructor} explains everything in a way that just makes sense. Highly recommend.',
        ),
      ];

  /// Fraction of reviews at each star level, 5-star first.
  List<double> get ratingBreakdown => const [0.72, 0.18, 0.06, 0.03, 0.01];
}

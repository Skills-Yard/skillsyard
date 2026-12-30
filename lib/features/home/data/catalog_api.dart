import '../../../core/network/graphql_client.dart';
import '../../course_detail/models/remote_course_detail.dart';
import '../models/remote_category.dart';
import '../models/remote_course_summary.dart';

class Catalog {
  const Catalog({required this.categories, required this.courses});

  final List<RemoteCategory> categories;
  final List<RemoteCourseSummary> courses;
}

class CatalogApi {
  CatalogApi._();

  static const String _catalogQuery =
      '{ getCategory { _id slug title icon index } '
      'getCourses { _id title slug coverImg level duration category price { currency amount } } }';

  static Future<Catalog> fetchCatalog() async {
    final data = await GraphqlClient.query(_catalogQuery);
    final categories =
        (data['getCategory'] as List<dynamic>)
            .map((e) => RemoteCategory.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.index.compareTo(b.index));
    final courses = (data['getCourses'] as List<dynamic>)
        .map((e) => RemoteCourseSummary.fromJson(e as Map<String, dynamic>))
        .toList();
    return Catalog(categories: categories, courses: courses);
  }

  static Future<RemoteCourseDetail> fetchCourseDetail(String slug) async {
    final query =
        'query { getCourseBySlug(slug: "$slug") { _id slug courseCode category tags title '
        'description summary coverImg coverVideo collectionId headerBg headerList '
        'instructorNames level duration price { currency amount } '
        'courseOverview { description image learnings } '
        'courseDetails { description image } '
        'courseCurriculum { description curriculumPdf milestones { _id title description '
        'modules { _id title description lessons { '
        '... on CourseLessonVideo { type title } ... on CourseLessonQuiz { type title } '
        '... on CourseLessonReading { type title } ... on CourseLessonCodingQuiz { type title } '
        '... on CourseLessonAssignment { type title } } } } } '
        'courseFeatures { description image featureList } '
        'toolsUsed { description image tools { head img } } '
        'careerOpportunities { icon heading } '
        'courseFaq { question answer } } }';
    final data = await GraphqlClient.query(query);
    return RemoteCourseDetail.fromJson(data['getCourseBySlug'] as Map<String, dynamic>);
  }
}

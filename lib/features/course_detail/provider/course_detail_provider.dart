import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/data/catalog_api.dart';
import '../models/remote_course_detail.dart';

final courseDetailProvider =
    FutureProvider.family<RemoteCourseDetail, String>((ref, slug) {
  return CatalogApi.fetchCourseDetail(slug);
});

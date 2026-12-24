class ApiEndpoints {
  ApiEndpoints._();

  // Auth.
  static const String googleLogin = '/auth/google/login';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Transactions.
  static const String createTransaction = '/transactions';
  static const String verifyTransaction = '/transactions/verify';

  // Enrollments.
  static const String myCourses = '/student-courses/my-courses';

  // Lesson video playback.
  static String lessonVideoUrl(String courseId, String videoId) =>
      '/video/$courseId/video-url/$videoId';

  // Per-lesson progress tracking.
  static String lessonInProgress(String courseId, String lessonId) =>
      '/lesson-progress/course/$courseId/lesson/$lessonId/in-progress';
  static String lessonVideoProgress(String courseId, String lessonId) =>
      '/lesson-progress/course/$courseId/lesson/$lessonId/video';
  static String lessonComplete(String courseId, String lessonId) =>
      '/lesson-progress/course/$courseId/lesson/$lessonId/complete';

  // Wishlist.
  static const String wishlist = '/user/profile/wishlist';
  static String wishlistCourse(String courseId) => '/user/profile/wishlist/$courseId';

  // Promotional campaigns.
  static const String promotionalCampaign = '/promotional-campaign';
}

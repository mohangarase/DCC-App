class ApiEndpoints {
  ApiEndpoints._();

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  static const String profile = '/students/profile';
  static const String changePassword = '/students/change-password';

  static const String categories = '/categories';
  static const String quizzes = '/quizzes';
  static String quizDetail(String id) => '/quizzes/$id';
  static String quizStart(String id) => '/quizzes/$id/start';
  static String quizSubmit(String id) => '/quizzes/$id/submit';
  static String quizLeaderboard(String id) => '/quizzes/$id/leaderboard';
  static const String globalLeaderboard = '/leaderboard';

  static const String resultsDashboard = '/results/dashboard';
  static const String results = '/results';
  static String resultDetail(String id) => '/results/$id';

  static const String studyMaterials = '/study-materials';
  static const String videos = '/videos';
  static const String settings = '/settings';
  static const String publicCourses = '/public/courses';
  static const String publicBatches = '/public/batches';
  static const String publicAdmissions = '/public/admissions';
  static const String trackAdmission = '/public/admissions/track';
  static const String myAcademics = '/students/my-academics';
  static const String announcements = '/announcements';
  static const String notifications = '/notifications';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String markAllNotificationsRead = '/notifications/read-all';
}

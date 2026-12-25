import 'package:flutter/material.dart';
import '../models/result_model.dart';
import '../screens/announcements/announcements_screen.dart';
import '../screens/institute/courses_catalog_screen.dart';
import '../screens/institute/my_academics_screen.dart';
import '../screens/institute/online_admission_screen.dart';
import '../screens/institute/public_home_screen.dart';
import '../screens/live_classroom/live_classroom_screen.dart';
import '../screens/typing/typing_practice_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/leaderboard/leaderboard_screen.dart';
import '../screens/main/main_shell_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/profile/about_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/help_support_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/quiz/quiz_categories_screen.dart';
import '../screens/quiz/quiz_instructions_screen.dart';
import '../screens/quiz/quiz_list_screen.dart';
import '../screens/quiz/quiz_playing_screen.dart';
import '../screens/result/detailed_result_screen.dart';
import '../screens/result/quiz_result_screen.dart';
import '../screens/result/result_history_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/study_materials/study_materials_screen.dart';
import '../screens/videos/video_lectures_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String mainShell = '/home';
  static const String quizCategories = '/quiz-categories';
  static const String quizList = '/quiz-list';
  static const String quizInstructions = '/quiz-instructions';
  static const String quizPlaying = '/quiz-playing';
  static const String quizResult = '/quiz-result';
  static const String resultHistory = '/result-history';
  static const String detailedResult = '/detailed-result';
  static const String leaderboard = '/leaderboard';
  static const String studyMaterials = '/study-materials';
  static const String videos = '/videos';
  static const String publicHome = '/institute-home';
  static const String coursesCatalog = '/courses-catalog';
  static const String onlineAdmission = '/online-admission';
  static const String myAcademics = '/my-academics';
  static const String liveClassroom = '/live-classroom';
  static const String typing = '/typing';
  static const String announcements = '/announcements';
  static const String notifications = '/notifications';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String helpSupport = '/help-support';
}

class AppRouter {
  static Route<dynamic> _animatedRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _animatedRoute(const SplashScreen());
      case AppRoutes.onboarding:
        return _animatedRoute(const OnboardingScreen());
      case AppRoutes.login:
        return _animatedRoute(const LoginScreen());
      case AppRoutes.signup:
        return _animatedRoute(const SignUpScreen());
      case AppRoutes.forgotPassword:
        return _animatedRoute(const ForgotPasswordScreen());
      case AppRoutes.mainShell:
        return _animatedRoute(const MainShellScreen());
      case AppRoutes.quizCategories:
        return _animatedRoute(const QuizCategoriesScreen());
      case AppRoutes.quizList:
        final args = settings.arguments as Map<String, String?>?;
        return _animatedRoute(
          QuizListScreen(
            categoryId: args?['categoryId'],
            categoryName: args?['categoryName'],
          ),
        );
      case AppRoutes.quizInstructions:
        final quizId = settings.arguments as String;
        return _animatedRoute(QuizInstructionsScreen(quizId: quizId));
      case AppRoutes.quizPlaying:
        final quizId = settings.arguments as String;
        return _animatedRoute(QuizPlayingScreen(quizId: quizId));
      case AppRoutes.quizResult:
        final result = settings.arguments as DetailedResultModel;
        return _animatedRoute(QuizResultScreen(result: result));
      case AppRoutes.resultHistory:
        return _animatedRoute(const ResultHistoryScreen());
      case AppRoutes.detailedResult:
        final resultId = settings.arguments as String;
        return _animatedRoute(DetailedResultScreen(resultId: resultId));
      case AppRoutes.leaderboard:
        final quizId = settings.arguments as String?;
        return _animatedRoute(LeaderboardScreen(quizId: quizId));
      case AppRoutes.studyMaterials:
        return _animatedRoute(const StudyMaterialsScreen());
      case AppRoutes.videos:
        return _animatedRoute(const VideoLecturesScreen());
      case AppRoutes.publicHome:
        return _animatedRoute(const PublicHomeScreen());
      case AppRoutes.coursesCatalog:
        return _animatedRoute(const CoursesCatalogScreen());
      case AppRoutes.onlineAdmission:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return _animatedRoute(
            OnlineAdmissionScreen(
              initialCourseId: args['courseId']?.toString(),
              initialBatchId: args['batchId']?.toString(),
              initialTab: (args['initialTab'] as int?) ?? 0,
            ),
          );
        }
        return _animatedRoute(OnlineAdmissionScreen(initialCourseId: args as String?));
      case AppRoutes.myAcademics:
        return _animatedRoute(const MyAcademicsScreen());
      case AppRoutes.liveClassroom:
        return _animatedRoute(const LiveClassroomScreen());
      case AppRoutes.typing:
        return _animatedRoute(const TypingPracticeScreen());
      case AppRoutes.announcements:
        return _animatedRoute(const AnnouncementsScreen());
      case AppRoutes.notifications:
        return _animatedRoute(const NotificationsScreen());
      case AppRoutes.editProfile:
        return _animatedRoute(const EditProfileScreen());
      case AppRoutes.settings:
        return _animatedRoute(const SettingsScreen());
      case AppRoutes.about:
        return _animatedRoute(const AboutScreen());
      case AppRoutes.helpSupport:
        return _animatedRoute(const HelpSupportScreen());
      default:
        return _animatedRoute(const SplashScreen());
    }
  }
}

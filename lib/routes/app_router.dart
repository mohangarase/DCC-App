import 'package:flutter/material.dart';
import '../models/result_model.dart';
import '../screens/announcements/announcements_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/leaderboard/leaderboard_screen.dart';
import '../screens/main/main_shell_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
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
  static const String announcements = '/announcements';
  static const String notifications = '/notifications';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String helpSupport = '/help-support';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.signup:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case AppRoutes.mainShell:
        return MaterialPageRoute(builder: (_) => const MainShellScreen());
      case AppRoutes.quizCategories:
        return MaterialPageRoute(builder: (_) => const QuizCategoriesScreen());
      case AppRoutes.quizList:
        final args = settings.arguments as Map<String, String?>?;
        return MaterialPageRoute(
          builder: (_) => QuizListScreen(
            categoryId: args?['categoryId'],
            categoryName: args?['categoryName'],
          ),
        );
      case AppRoutes.quizInstructions:
        final quizId = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => QuizInstructionsScreen(quizId: quizId));
      case AppRoutes.quizPlaying:
        final quizId = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => QuizPlayingScreen(quizId: quizId));
      case AppRoutes.quizResult:
        final result = settings.arguments as DetailedResultModel;
        return MaterialPageRoute(builder: (_) => QuizResultScreen(result: result));
      case AppRoutes.resultHistory:
        return MaterialPageRoute(builder: (_) => const ResultHistoryScreen());
      case AppRoutes.detailedResult:
        final resultId = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => DetailedResultScreen(resultId: resultId));
      case AppRoutes.leaderboard:
        final quizId = settings.arguments as String?;
        return MaterialPageRoute(builder: (_) => LeaderboardScreen(quizId: quizId));
      case AppRoutes.studyMaterials:
        return MaterialPageRoute(builder: (_) => const StudyMaterialsScreen());
      case AppRoutes.announcements:
        return MaterialPageRoute(builder: (_) => const AnnouncementsScreen());
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case AppRoutes.editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case AppRoutes.helpSupport:
        return MaterialPageRoute(builder: (_) => const HelpSupportScreen());
      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/dio_client.dart';
import '../core/storage/prefs_service.dart';
import '../core/storage/secure_storage_service.dart';
import '../models/category_model.dart';
import '../models/misc_models.dart';
import '../models/quiz_model.dart';
import '../models/result_model.dart';
import '../models/user_model.dart';
import '../services/dcc_api_service.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) => SecureStorageService());
final prefsServiceProvider = Provider<PrefsService>((ref) => PrefsService());

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return DioClient(
    secureStorage: storage,
    onUnauthorized: () {
      ref.read(authProvider.notifier).forceLogout();
    },
  );
});

final apiServiceProvider = Provider<DccApiService>((ref) {
  return DccApiService(ref.watch(dioClientProvider).dio);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final PrefsService _prefs;

  ThemeModeNotifier(this._prefs) : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    state = await _prefs.getThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _prefs.setThemeMode(mode);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(prefsServiceProvider));
});

enum AuthStatus { initial, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;
  AuthNotifier(this._ref) : super(const AuthState());

  DccApiService get _api => _ref.read(apiServiceProvider);
  SecureStorageService get _storage => _ref.read(secureStorageProvider);

  Future<bool> checkSession() async {
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return false;
    }
    try {
      final user = await _api.getProfile();
      state = AuthState(status: AuthStatus.authenticated, user: user);
      return true;
    } catch (_) {
      await _storage.clearToken();
      state = const AuthState(status: AuthStatus.unauthenticated);
      return false;
    }
  }

  Future<bool> login({required String mobile, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.login(mobile: mobile, password: password);
      await _storage.saveToken(res.token);
      state = AuthState(status: AuthStatus.authenticated, user: res.user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String mobile,
    required String password,
    required String confirmPassword,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.register(
        fullName: fullName,
        mobile: mobile,
        password: password,
        confirmPassword: confirmPassword,
      );
      await _storage.saveToken(res.token);
      state = AuthState(status: AuthStatus.authenticated, user: res.user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? imagePath,
    List<int>? imageBytes,
    String? imageFilename,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updated = await _api.updateProfile(
        fullName: fullName,
        imagePath: imagePath,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
      state = state.copyWith(isLoading: false, user: updated);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void forceLogout() {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

final dashboardProvider = FutureProvider.autoDispose<DashboardDataModel>((ref) {
  return ref.watch(apiServiceProvider).getDashboard();
});

final categoriesProvider = FutureProvider.autoDispose<List<CategoryModel>>((ref) {
  return ref.watch(apiServiceProvider).getCategories();
});

final quizzesProvider = FutureProvider.autoDispose.family<List<QuizModel>, String?>((ref, categoryId) {
  return ref.watch(apiServiceProvider).getQuizzes(categoryId: categoryId);
});

final quizDetailProvider = FutureProvider.autoDispose.family<QuizModel, String>((ref, quizId) {
  return ref.watch(apiServiceProvider).getQuizById(quizId);
});

final resultsProvider = FutureProvider.autoDispose<List<ResultSummaryModel>>((ref) {
  return ref.watch(apiServiceProvider).getResults();
});

final resultDetailProvider = FutureProvider.autoDispose.family<DetailedResultModel, String>((ref, resultId) {
  return ref.watch(apiServiceProvider).getResultDetail(resultId);
});

final leaderboardProvider = FutureProvider.autoDispose.family<List<LeaderboardEntryModel>, String?>((ref, quizId) {
  return ref.watch(apiServiceProvider).getLeaderboard(quizId: quizId);
});

final materialsProvider = FutureProvider.autoDispose.family<List<StudyMaterialModel>, String?>((ref, categoryId) {
  return ref.watch(apiServiceProvider).getStudyMaterials(categoryId: categoryId);
});

final announcementsProvider = FutureProvider.autoDispose<List<AnnouncementModel>>((ref) {
  return ref.watch(apiServiceProvider).getAnnouncements();
});

final notificationsProvider = FutureProvider.autoDispose<List<NotificationModel>>((ref) {
  return ref.watch(apiServiceProvider).getNotifications();
});

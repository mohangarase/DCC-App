import 'package:dio/dio.dart';
import '../core/config/api_endpoints.dart';
import '../core/network/api_exception.dart';
import '../models/category_model.dart';
import '../models/institute_models.dart';
import '../models/live_session_model.dart';
import '../models/misc_models.dart';
import '../models/question_model.dart';
import '../models/quiz_model.dart';
import '../models/result_model.dart';
import '../models/typing_models.dart';
import '../models/user_model.dart';

class DccApiService {
  final Dio _dio;
  DccApiService(this._dio);

  Future<({String token, UserModel user})> register({
    required String fullName,
    required String mobile,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.register, data: {
        'fullName': fullName,
        'mobile': mobile,
        'password': password,
        'confirmPassword': confirmPassword,
      });
      final data = res.data['data'] as Map<String, dynamic>;
      return (
        token: data['token'].toString(),
        user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({String token, UserModel user})> login({
    required String mobile,
    required String password,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.login, data: {
        'mobile': mobile,
        'password': password,
      });
      final data = res.data['data'] as Map<String, dynamic>;
      return (
        token: data['token'].toString(),
        user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({String token, UserModel user})> refreshSession() async {
    try {
      final res = await _dio.post(ApiEndpoints.refresh);
      final data = res.data['data'] as Map<String, dynamic>;
      return (
        token: data['token'].toString(),
        user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({String message, String? devOtp})> forgotPassword(String mobile) async {
    try {
      final res = await _dio.post(ApiEndpoints.forgotPassword, data: {'mobile': mobile});
      final data = res.data['data'] as Map<String, dynamic>?;
      return (
        message: (res.data['message'] ?? 'OTP sent').toString(),
        devOtp: data?['devOtp']?.toString(),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> resetPassword({
    required String mobile,
    required String otp,
    required String newPassword,
  }) async {
    try {
      await _dio.post(ApiEndpoints.resetPassword, data: {
        'mobile': mobile,
        'otp': otp,
        'newPassword': newPassword,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final res = await _dio.get(ApiEndpoints.profile);
      return UserModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> updateProfile({
    required String fullName,
    String? imagePath,
    List<int>? imageBytes,
    String? imageFilename,
  }) async {
    try {
      final formData = FormData.fromMap({'fullName': fullName});
      if (imageBytes != null && imageFilename != null) {
        formData.files.add(
          MapEntry('profilePhoto', MultipartFile.fromBytes(imageBytes, filename: imageFilename)),
        );
      } else if (imagePath != null && imagePath.isNotEmpty) {
        formData.files.add(
          MapEntry('profilePhoto', await MultipartFile.fromFile(imagePath)),
        );
      }
      final res = await _dio.put(ApiEndpoints.profile, data: formData);
      return UserModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.put(ApiEndpoints.changePassword, data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> deleteAccount(String password) async {
    try {
      await _dio.delete(ApiEndpoints.deleteAccount, data: {'password': password});
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<DashboardDataModel> getDashboard() async {
    try {
      final res = await _dio.get(ApiEndpoints.resultsDashboard);
      return DashboardDataModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final res = await _dio.get(ApiEndpoints.categories);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<QuizModel>> getQuizzes({String? categoryId, String? search}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.quizzes,
        queryParameters: {
          if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(QuizModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<QuizModel> getQuizById(String id) async {
    try {
      final res = await _dio.get(ApiEndpoints.quizDetail(id));
      return QuizModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<QuizStartSession> startQuiz(String id) async {
    try {
      final res = await _dio.post(ApiEndpoints.quizStart(id));
      return QuizStartSession.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<DetailedResultModel> submitQuiz({
    required String quizId,
    required List<Map<String, dynamic>> answers,
    bool autoSubmitted = false,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.quizSubmit(quizId), data: {
        'answers': answers,
        'autoSubmitted': autoSubmitted,
      });
      return DetailedResultModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<ResultSummaryModel>> getResults() async {
    try {
      final res = await _dio.get(ApiEndpoints.results);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ResultSummaryModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<DetailedResultModel> getResultDetail(String resultId) async {
    try {
      final res = await _dio.get(ApiEndpoints.resultDetail(resultId));
      return DetailedResultModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<LeaderboardEntryModel>> getLeaderboard({String? quizId}) async {
    try {
      if (quizId != null && quizId.isNotEmpty) {
        final res = await _dio.get(ApiEndpoints.quizLeaderboard(quizId));
        final list = res.data['data']['leaderboard'] as List? ?? [];
        return list.whereType<Map<String, dynamic>>().map(LeaderboardEntryModel.fromJson).toList();
      }
      final res = await _dio.get(ApiEndpoints.globalLeaderboard);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(LeaderboardEntryModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<StudyMaterialModel>> getStudyMaterials({String? categoryId, String? courseId}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.studyMaterials,
        queryParameters: {
          if (courseId != null && courseId.isNotEmpty) 'courseId': courseId,
          if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
        },
      );
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(StudyMaterialModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<VideoLectureModel>> getVideos({String? categoryId, String? courseId}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.videos,
        queryParameters: {
          if (courseId != null && courseId.isNotEmpty) 'courseId': courseId,
          if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
        },
      );
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(VideoLectureModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CenterSettingsModel> getSettings() async {
    try {
      final res = await _dio.get(ApiEndpoints.settings);
      return CenterSettingsModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<CourseModel>> getPublicCourses() async {
    try {
      final res = await _dio.get(ApiEndpoints.publicCourses);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(CourseModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<BatchModel>> getPublicBatches({String? courseId}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.publicBatches,
        queryParameters: {
          if (courseId != null && courseId.isNotEmpty) 'courseId': courseId,
        },
      );
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(BatchModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<AdmissionModel> submitOnlineAdmission({
    required Map<String, String> fields,
    List<int>? photoBytes,
    String? photoFilename,
  }) async {
    try {
      final formData = FormData.fromMap({
        ...fields,
        if (photoBytes != null && photoBytes.isNotEmpty)
          'photo': MultipartFile.fromBytes(
            photoBytes,
            filename: photoFilename ?? 'photo.jpg',
          ),
      });
      final res = await _dio.post(ApiEndpoints.publicAdmissions, data: formData);
      return AdmissionModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<AdmissionModel> trackAdmission({
    String? admissionNumber,
    String? mobile,
  }) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.trackAdmission,
        queryParameters: {
          if (admissionNumber != null && admissionNumber.isNotEmpty)
            'admissionNumber': admissionNumber,
          if (mobile != null && mobile.isNotEmpty) 'mobile': mobile,
        },
      );
      return AdmissionModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<MyAcademicsModel> getMyAcademics() async {
    try {
      final res = await _dio.get(ApiEndpoints.myAcademics);
      return MyAcademicsModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<AnnouncementModel>> getAnnouncements() async {
    try {
      final res = await _dio.get(ApiEndpoints.announcements);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AnnouncementModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final res = await _dio.get(ApiEndpoints.notifications);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> markNotificationRead(String id) async {
    try {
      await _dio.patch(ApiEndpoints.markNotificationRead(id));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> markAllNotificationsRead() async {
    try {
      await _dio.patch(ApiEndpoints.markAllNotificationsRead);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<TypingParagraphModel>> getTypingParagraphs() async {
    try {
      final res = await _dio.get(ApiEndpoints.typingParagraphs);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TypingParagraphModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<TypingResultModel> submitTypingTest({
    required String paragraphId,
    required String paragraphTitle,
    required int durationMinutes,
    required int timeTakenSeconds,
    required int totalTypedChars,
    required int correctChars,
    required int totalMistakes,
    int uncorrectedErrors = 0,
    int backspaceCount = 0,
    bool completedParagraph = false,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.typingSubmit, data: {
        'paragraphId': paragraphId,
        'paragraphTitle': paragraphTitle,
        'durationMinutes': durationMinutes,
        'timeTakenSeconds': timeTakenSeconds,
        'totalTypedChars': totalTypedChars,
        'correctChars': correctChars,
        'totalMistakes': totalMistakes,
        'uncorrectedErrors': uncorrectedErrors,
        'backspaceCount': backspaceCount,
        'completedParagraph': completedParagraph,
      });
      return TypingResultModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<TypingResultModel>> getMyTypingResults() async {
    try {
      final res = await _dio.get(ApiEndpoints.typingResults);
      return (res.data['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TypingResultModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<LiveSessionModel>> getActiveLiveSessions() async {
    try {
      final res = await _dio.get(ApiEndpoints.liveSessionsActive);
      final data = res.data['data'] as Map<String, dynamic>? ?? {};
      return (data['sessions'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(LiveSessionModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({LiveSessionModel session, String peerId, List<dynamic> iceServers})> joinLiveSession(
    String sessionId,
  ) async {
    try {
      final res = await _dio.post(ApiEndpoints.liveSessionJoin(sessionId), data: {});
      final data = res.data['data'] as Map<String, dynamic>;
      return (
        session: LiveSessionModel.fromJson(data['session'] as Map<String, dynamic>),
        peerId: data['peerId'].toString(),
        iceServers: (data['iceServers'] as List? ?? []),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> leaveLiveSession(String sessionId, {required String peerId}) async {
    try {
      await _dio.post(ApiEndpoints.liveSessionLeave(sessionId), data: {'peerId': peerId});
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> sendLiveSignal({
    required String sessionId,
    required String fromPeerId,
    required String toPeerId,
    required String type,
    required Map<String, dynamic> payload,
  }) async {
    try {
      await _dio.post(ApiEndpoints.liveSessionSignal(sessionId), data: {
        'fromPeerId': fromPeerId,
        'toPeerId': toPeerId,
        'type': type,
        'payload': payload,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> pollLiveSignals({
    required String sessionId,
    required String peerId,
  }) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.liveSessionSignals(sessionId),
        queryParameters: {'peerId': peerId},
      );
      return res.data['data'] as Map<String, dynamic>? ?? {};
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

import 'quiz_model.dart';
import 'result_model.dart';

class StudyMaterialModel {
  final String id;
  final String title;
  final String description;
  final String categoryName;
  final String courseId;
  final String courseTitle;
  final String courseShortName;
  final String fileUrl;
  final String fileName;
  final int fileSizeBytes;

  StudyMaterialModel({
    required this.id,
    required this.title,
    this.description = '',
    this.categoryName = '',
    this.courseId = '',
    this.courseTitle = '',
    this.courseShortName = '',
    required this.fileUrl,
    required this.fileName,
    this.fileSizeBytes = 0,
  });

  String get courseLabel => courseShortName.isNotEmpty ? courseShortName : courseTitle;

  factory StudyMaterialModel.fromJson(Map<String, dynamic> json) {
    final cat = json['categoryId'];
    final catName = cat is Map<String, dynamic> ? (cat['name'] ?? '').toString() : '';
    final course = json['courseId'];
    final courseId =
        course is Map<String, dynamic> ? (course['_id'] ?? '').toString() : (course ?? '').toString();
    final courseTitle = course is Map<String, dynamic> ? (course['title'] ?? '').toString() : '';
    final courseShortName =
        course is Map<String, dynamic> ? (course['shortName'] ?? '').toString() : '';
    return StudyMaterialModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      categoryName: catName,
      courseId: courseId,
      courseTitle: courseTitle,
      courseShortName: courseShortName,
      fileUrl: (json['fileUrl'] ?? '').toString(),
      fileName: (json['fileName'] ?? '').toString(),
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
    );
  }
}

class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool isPinned;
  final DateTime? createdAt;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    this.type = 'general',
    this.isPinned = false,
    this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      type: (json['type'] ?? 'general').toString(),
      isPinned: json['isPinned'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      isRead: json['isRead'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}

class LeaderboardEntryModel {
  final int rank;
  final String studentName;
  final int obtainedMarks;
  final int totalMarks;
  final double percentage;
  final bool isCurrentUser;

  LeaderboardEntryModel({
    required this.rank,
    required this.studentName,
    required this.obtainedMarks,
    required this.totalMarks,
    required this.percentage,
    this.isCurrentUser = false,
  });

  factory LeaderboardEntryModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntryModel(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      studentName: (json['studentName'] ?? 'Student').toString(),
      obtainedMarks: (json['obtainedMarks'] ?? json['totalObtainedMarks'] as num?)?.toInt() ?? 0,
      totalMarks: (json['totalMarks'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] ?? json['averagePercentage'] as num?)?.toDouble() ?? 0,
      isCurrentUser: json['isCurrentUser'] as bool? ?? false,
    );
  }
}

class DashboardDataModel {
  final int totalQuizzes;
  final int completedQuizzes;
  final double averageScore;
  final double bestScore;
  final int unreadNotificationsCount;
  final List<ResultSummaryModel> recentResults;
  final List<QuizModel> availableQuizzes;
  final List<AnnouncementModel> recentAnnouncements;

  DashboardDataModel({
    required this.totalQuizzes,
    required this.completedQuizzes,
    required this.averageScore,
    required this.bestScore,
    required this.unreadNotificationsCount,
    required this.recentResults,
    required this.availableQuizzes,
    required this.recentAnnouncements,
  });

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? {};
    return DashboardDataModel(
      totalQuizzes: (stats['totalQuizzes'] as num?)?.toInt() ?? 0,
      completedQuizzes: (stats['completedQuizzes'] as num?)?.toInt() ?? 0,
      averageScore: (stats['averageScore'] as num?)?.toDouble() ?? 0,
      bestScore: (stats['bestScore'] as num?)?.toDouble() ?? 0,
      unreadNotificationsCount: (json['unreadNotificationsCount'] as num?)?.toInt() ?? 0,
      recentResults: (json['recentResults'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ResultSummaryModel.fromJson)
          .toList(),
      availableQuizzes: (json['availableQuizzes'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(QuizModel.fromJson)
          .toList(),
      recentAnnouncements: (json['recentAnnouncements'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AnnouncementModel.fromJson)
          .toList(),
    );
  }
}

class VideoLectureModel {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String categoryName;
  final String courseId;
  final String courseTitle;
  final String courseShortName;
  final String youtubeUrl;
  final String youtubeId;
  final String thumbnailUrl;
  final String durationLabel;

  VideoLectureModel({
    required this.id,
    required this.title,
    this.description = '',
    this.categoryId = '',
    this.categoryName = '',
    this.courseId = '',
    this.courseTitle = '',
    this.courseShortName = '',
    required this.youtubeUrl,
    required this.youtubeId,
    this.thumbnailUrl = '',
    this.durationLabel = '',
  });

  String get courseLabel => courseShortName.isNotEmpty ? courseShortName : courseTitle;

  factory VideoLectureModel.fromJson(Map<String, dynamic> json) {
    final cat = json['categoryId'];
    final catId = cat is Map<String, dynamic> ? (cat['_id'] ?? '').toString() : (cat ?? '').toString();
    final catName = cat is Map<String, dynamic> ? (cat['name'] ?? '').toString() : '';

    final course = json['courseId'];
    final courseId =
        course is Map<String, dynamic> ? (course['_id'] ?? '').toString() : (course ?? '').toString();
    final courseTitle = course is Map<String, dynamic> ? (course['title'] ?? '').toString() : '';
    final courseShortName =
        course is Map<String, dynamic> ? (course['shortName'] ?? '').toString() : '';

    return VideoLectureModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      categoryId: catId,
      categoryName: catName,
      courseId: courseId,
      courseTitle: courseTitle,
      courseShortName: courseShortName,
      youtubeUrl: (json['youtubeUrl'] ?? '').toString(),
      youtubeId: (json['youtubeId'] ?? '').toString(),
      thumbnailUrl: (json['thumbnailUrl'] ?? '').toString(),
      durationLabel: (json['durationLabel'] ?? '').toString(),
    );
  }
}

class CenterSettingsModel {
  final String centerName;
  final String address;
  final String timings;
  final String callNumber;
  final String whatsappNumber;
  final String supportEmail;
  final String aboutText;
  final String directorName;
  final String establishedYear;

  const CenterSettingsModel({
    required this.centerName,
    required this.address,
    required this.timings,
    required this.callNumber,
    required this.whatsappNumber,
    this.supportEmail = '',
    this.aboutText = '',
    this.directorName = '',
    this.establishedYear = '',
  });

  factory CenterSettingsModel.fromJson(Map<String, dynamic> json) {
    return CenterSettingsModel(
      centerName: (json['centerName'] ?? 'Dhakshita Computer Center').toString(),
      address: (json['address'] ?? '').toString(),
      timings: (json['timings'] ?? 'Mon - Sat: 8:00 AM to 7:00 PM').toString(),
      callNumber: (json['callNumber'] ?? '+919999999999').toString(),
      whatsappNumber: (json['whatsappNumber'] ?? '919999999999').toString(),
      supportEmail: (json['supportEmail'] ?? '').toString(),
      aboutText: (json['aboutText'] ?? '').toString(),
      directorName: (json['directorName'] ?? '').toString(),
      establishedYear: (json['establishedYear'] ?? '').toString(),
    );
  }
}

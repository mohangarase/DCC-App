class CourseSubjectModel {
  final String code;
  final String name;
  final bool hasPractical;
  final List<String> topics;

  CourseSubjectModel({
    this.code = '',
    required this.name,
    this.hasPractical = false,
    this.topics = const [],
  });

  factory CourseSubjectModel.fromJson(Map<String, dynamic> json) {
    return CourseSubjectModel(
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      hasPractical: json['hasPractical'] as bool? ?? false,
      topics: (json['topics'] as List? ?? []).map((e) => e.toString()).toList(),
    );
  }
}

class CourseSemesterModel {
  final int semesterNumber;
  final String title;
  final List<CourseSubjectModel> subjects;

  CourseSemesterModel({
    required this.semesterNumber,
    required this.title,
    this.subjects = const [],
  });

  factory CourseSemesterModel.fromJson(Map<String, dynamic> json) {
    return CourseSemesterModel(
      semesterNumber: (json['semesterNumber'] as num?)?.toInt() ?? 1,
      title: (json['title'] ?? '').toString(),
      subjects: (json['subjects'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(CourseSubjectModel.fromJson)
          .toList(),
    );
  }
}

class CourseModel {
  final String id;
  final String code;
  final String slug;
  final String title;
  final String shortName;
  final String programType;
  final String durationLabel;
  final double totalFee;
  final double registrationFee;
  final String eligibility;
  final String description;
  final List<String> highlights;
  final List<CourseSemesterModel> semesters;
  final int openBatchCount;
  final int availableSeats;

  CourseModel({
    required this.id,
    required this.code,
    required this.slug,
    required this.title,
    this.shortName = '',
    this.programType = 'other',
    required this.durationLabel,
    this.totalFee = 0,
    this.registrationFee = 0,
    this.eligibility = '',
    this.description = '',
    this.highlights = const [],
    this.semesters = const [],
    this.openBatchCount = 0,
    this.availableSeats = 0,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: (json['_id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      shortName: (json['shortName'] ?? '').toString(),
      programType: (json['programType'] ?? 'other').toString(),
      durationLabel: (json['durationLabel'] ?? '').toString(),
      totalFee: (json['totalFee'] as num?)?.toDouble() ?? 0,
      registrationFee: (json['registrationFee'] as num?)?.toDouble() ?? 0,
      eligibility: (json['eligibility'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      highlights: (json['highlights'] as List? ?? []).map((e) => e.toString()).toList(),
      semesters: (json['semesters'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(CourseSemesterModel.fromJson)
          .toList(),
      openBatchCount: (json['openBatchCount'] as num?)?.toInt() ?? 0,
      availableSeats: (json['availableSeats'] as num?)?.toInt() ?? 0,
    );
  }
}

class BatchModel {
  final String id;
  final String name;
  final String code;
  final String courseId;
  final String courseTitle;
  final String timing;
  final String daysOfWeek;
  final DateTime? startDate;
  final int maxCapacity;
  final int enrolledCount;
  final int availableSeats;
  final String roomName;
  final String status;

  BatchModel({
    required this.id,
    required this.name,
    required this.code,
    this.courseId = '',
    this.courseTitle = '',
    required this.timing,
    this.daysOfWeek = 'Mon - Sat',
    this.startDate,
    this.maxCapacity = 30,
    this.enrolledCount = 0,
    this.availableSeats = 0,
    this.roomName = '',
    this.status = 'active',
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    final c = json['courseId'];
    final cId = c is Map<String, dynamic> ? (c['_id'] ?? '').toString() : (c ?? '').toString();
    final cTitle = c is Map<String, dynamic> ? (c['title'] ?? '').toString() : '';
    final maxCap = (json['maxCapacity'] as num?)?.toInt() ?? 30;
    final enrolled = (json['enrolledCount'] as num?)?.toInt() ?? 0;
    final free = (json['availableSeats'] as num?)?.toInt() ?? (maxCap - enrolled).clamp(0, maxCap);

    return BatchModel(
      id: (json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      courseId: cId,
      courseTitle: cTitle,
      timing: (json['timing'] ?? '').toString(),
      daysOfWeek: (json['daysOfWeek'] ?? 'Mon - Sat').toString(),
      startDate: json['startDate'] != null ? DateTime.tryParse(json['startDate'].toString()) : null,
      maxCapacity: maxCap,
      enrolledCount: enrolled,
      availableSeats: free,
      roomName: (json['roomName'] ?? '').toString(),
      status: (json['status'] ?? 'active').toString(),
    );
  }
}

class AdmissionModel {
  final String id;
  final String admissionNumber;
  final String fullName;
  final String mobile;
  final String status;
  final String paymentStatus;
  final String courseTitle;
  final String batchName;
  final String batchTiming;
  final String rollNumber;
  final String remarks;

  AdmissionModel({
    required this.id,
    required this.admissionNumber,
    required this.fullName,
    required this.mobile,
    required this.status,
    this.paymentStatus = 'pending',
    this.courseTitle = '',
    this.batchName = '',
    this.batchTiming = '',
    this.rollNumber = '',
    this.remarks = '',
  });

  factory AdmissionModel.fromJson(Map<String, dynamic> json) {
    final c = json['courseId'] ?? json['course'];
    final b = json['batchId'] ?? json['batch'];
    return AdmissionModel(
      id: (json['_id'] ?? '').toString(),
      admissionNumber: (json['admissionNumber'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      paymentStatus: (json['paymentStatus'] ?? 'pending').toString(),
      courseTitle: c is Map<String, dynamic> ? (c['title'] ?? '').toString() : '',
      batchName: b is Map<String, dynamic> ? (b['name'] ?? '').toString() : '',
      batchTiming: b is Map<String, dynamic> ? (b['timing'] ?? '').toString() : '',
      rollNumber: (json['rollNumber'] ?? '').toString(),
      remarks: (json['remarks'] ?? '').toString(),
    );
  }
}

class EnrollmentModel {
  final String id;
  final String rollNumber;
  final String status;
  final CourseModel? course;
  final BatchModel? batch;

  EnrollmentModel({
    required this.id,
    required this.rollNumber,
    required this.status,
    this.course,
    this.batch,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    final c = json['courseId'];
    final b = json['batchId'];
    return EnrollmentModel(
      id: (json['_id'] ?? '').toString(),
      rollNumber: (json['rollNumber'] ?? '').toString(),
      status: (json['status'] ?? 'active').toString(),
      course: c is Map<String, dynamic> ? CourseModel.fromJson(c) : null,
      batch: b is Map<String, dynamic> ? BatchModel.fromJson(b) : null,
    );
  }
}

class MyAcademicsModel {
  final List<EnrollmentModel> enrollments;
  final List<AdmissionModel> admissions;

  MyAcademicsModel({
    this.enrollments = const [],
    this.admissions = const [],
  });

  factory MyAcademicsModel.fromJson(Map<String, dynamic> json) {
    return MyAcademicsModel(
      enrollments: (json['enrollments'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(EnrollmentModel.fromJson)
          .toList(),
      admissions: (json['admissions'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AdmissionModel.fromJson)
          .toList(),
    );
  }
}

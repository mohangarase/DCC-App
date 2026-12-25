class LiveSessionModel {
  final String id;
  final String title;
  final String description;
  final String hostName;
  final String status;
  final DateTime? startedAt;
  final bool webcamEnabled;
  final bool screenShareEnabled;
  final String cameraStreamId;
  final String screenStreamId;
  final int connectedCount;

  LiveSessionModel({
    required this.id,
    required this.title,
    this.description = '',
    this.hostName = 'DCC Instructor',
    this.status = 'live',
    this.startedAt,
    this.webcamEnabled = true,
    this.screenShareEnabled = false,
    this.cameraStreamId = '',
    this.screenStreamId = '',
    this.connectedCount = 0,
  });

  factory LiveSessionModel.fromJson(Map<String, dynamic> json) {
    final host = json['host'];
    final hostName = host is Map<String, dynamic>
        ? (host['fullName'] ?? 'DCC Instructor').toString()
        : 'DCC Instructor';
    final meta = json['streamMeta'] as Map<String, dynamic>? ?? {};

    return LiveSessionModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? 'DCC Live Class').toString(),
      description: (json['description'] ?? '').toString(),
      hostName: hostName,
      status: (json['status'] ?? 'live').toString(),
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'].toString())
          : null,
      webcamEnabled: json['webcamEnabled'] as bool? ?? true,
      screenShareEnabled: json['screenShareEnabled'] as bool? ?? false,
      cameraStreamId: (meta['cameraStreamId'] ?? '').toString(),
      screenStreamId: (meta['screenStreamId'] ?? '').toString(),
      connectedCount: (json['connectedCount'] as num?)?.toInt() ?? 0,
    );
  }
}

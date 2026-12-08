class LiveStartResponse {
  final int status;
  final int liveId;
  final String channelName;

  LiveStartResponse({
    required this.status,
    required this.liveId,
    required this.channelName,
  });

  factory LiveStartResponse.fromJson(Map<String, dynamic> json) {
    return LiveStartResponse(
      status: json['status'] ?? 0,
      liveId: json['liveId'] ?? 0,
      channelName: json['channelName'] ?? '',
    );
  }
}

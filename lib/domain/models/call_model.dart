class CallModel {
  final String name;
  final String? image;
  final List<String>? groupImages;
  final String date;
  final String time;
  final CallType callType;
  final MediaType mediaType;
  final bool isMissed;
  final bool isGroup;

  CallModel({
    required this.name,
    this.image,
    this.groupImages,
    required this.date,
    required this.time,
    required this.callType,
    required this.mediaType,
    this.isMissed = false,
    this.isGroup = false,
  });
}

enum CallType { incoming, outgoing }

enum MediaType { audio, video }

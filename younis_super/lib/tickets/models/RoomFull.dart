class RoomFull {
  final bool roomFull;

  RoomFull({required this.roomFull});

  static RoomFull fromJson(Map<String, dynamic> json) =>
      RoomFull(roomFull: json['fullness']);

  Map<String, dynamic> toMap() {
    return {'fullness': roomFull};
  }
}

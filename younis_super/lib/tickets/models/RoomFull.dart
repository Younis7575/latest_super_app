import 'package:fuodz/utils/safe.dart';
class RoomFull {
  final bool roomFull;

  RoomFull({required this.roomFull});

  static RoomFull fromJson(Map<String, dynamic> json) =>
      RoomFull(roomFull: Safe.flag(json['fullness']));

  Map<String, dynamic> toMap() {
    return {'fullness': roomFull};
  }
}

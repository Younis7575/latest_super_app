import 'package:fuodz/utils/safe.dart';
class SliderDetails {
  final String imageUrl;
  final int id;

  SliderDetails({required this.id, required this.imageUrl});

  static SliderDetails fromJson(Map<String, dynamic> json) {
    return SliderDetails(
      id: Safe.integer(json['id'] ?? 0),
      imageUrl: Safe.str(json['image'] ?? ""),
    );
  }
}

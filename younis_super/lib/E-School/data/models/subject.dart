import 'package:fuodz/utils/safe.dart';
class Subject {
  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.bgColor,
    required this.image,
    required this.mediumId,
    required this.type,
  });
  late final int id;
  late final String name;
  late final String code;
  late final String bgColor;
  late final String image;
  late final int mediumId;
  late final String type;
  late final bool isSubjectImageSvg;

  String get subjectNameWithType => "$name ($type)";

  bool get showType => type == "Practical";

  Subject.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id'] ?? 0);
    name = Safe.str(json['name'] ?? "");
    code = Safe.str(json['code'] ?? "");
    bgColor = Safe.str(json['bg_color'] ?? "");
    image = Safe.str(json['image'] ?? "");
    mediumId = Safe.integer(json['medium_id'] ?? 0);
    type = Safe.str(json['type'] ?? "");
    final imageUrlParts = image.split(".");
    isSubjectImageSvg = imageUrlParts.last.toLowerCase() == "svg";
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['code'] = code;
    data['bg_color'] = bgColor;
    data['image'] = image;
    data['medium_id'] = mediumId;
    data['type'] = type;
    return data;
  }
}

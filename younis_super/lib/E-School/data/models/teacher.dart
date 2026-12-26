import 'package:fuodz/utils/safe.dart';
class Teacher {
  late final String subjectName;
  late final String profileUrl;
  late final String firstName;
  late final String lastName;
  late final String mobile;
  late final String email;

  Teacher.fromJson(Map<String, dynamic> json) {
    subjectName = Safe.str(json['subject'] == null ? "" : json['subject']?['name'] ?? "");
    profileUrl =
        Safe.str(json['teacher'] == null ? "" : json['teacher']?['user']?['image'] ?? "");
    firstName = Safe.str(json['teacher'] == null
        ? ""
        : json['teacher']?['user']?['first_name'] ?? "");
    lastName = Safe.str(json['teacher'] == null
        ? ""
        : json['teacher']?['user']?['last_name'] ?? "");
    mobile =
        Safe.str(json['teacher'] == null ? "" : json['teacher']?['user']?['mobile'] ?? "");
    email =
        Safe.str(json['teacher'] == null ? "" : json['teacher']?['user']?['email'] ?? "");
  }
}

import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/student.dart';

class Parent {
  Parent({
    required this.id,
    required this.gender,
    required this.email,
    required this.children,
    required this.mobile,
    required this.image,
    required this.dob,
    required this.status,
    required this.userId,
    required this.occupation,
    required this.lastName,
    required this.firstName,
  });
  late final int id;
  late final String gender;
  late final String email;
  late final String mobile;
  late final String image;
  late final String dob;
  late final int status;
  late final int userId;
  late final String occupation;
  late final String lastName;
  late final String firstName;
  late final List<Student> children;
  late final String currentAddress;

  late final String permanentAddress;

  //

  Parent.fromJson(Map<String, dynamic> json) {
    currentAddress = Safe.str(json['current_address'] ?? "");
    permanentAddress = Safe.str(json['permanent_address'] ?? "");
    id = Safe.integer(json['id'] ?? 0);
    gender = Safe.str(json['gender'] ?? "");
    email = Safe.str(json['email'] ?? "");
    mobile = Safe.str(json['mobile'] ?? "");
    image = Safe.str(json['image'] ?? "");
    dob = Safe.str(json['dob'] ?? "");
    status = Safe.integer(json['status'] ?? 0);
    userId = Safe.integer(json['user_id'] ?? 0);
    occupation = Safe.str(json['occupation'] ?? "");
    lastName = Safe.str(json['last_name'] ?? "");
    firstName = Safe.str(json['first_name'] ?? "");
    children = json['children'] == null
        ? []
        : (json['children'] as List)
            .map((studentJson) => Student.fromJson(Map.from(Safe.map(studentJson))))
            .toList();
  }

  String getFullName() {
    return "$firstName $lastName";
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['gender'] = gender;
    data['email'] = email;
    data['mobile'] = mobile;
    data['image'] = image;
    data['dob'] = dob;
    data['status'] = status;
    data['user_id'] = userId;
    data['occupation'] = occupation;
    data['last_name'] = lastName;
    data['first_name'] = firstName;
    data['children'] = children.map((student) => student.toJson()).toList();
    return data;
  }
}

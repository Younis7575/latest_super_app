
import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/api.dart';

class Movies {
  final String id;
  final String name;
  final String detail;
  final String image;
  final String room;
  final String room_name;
  final String duration;
  Movies(
      {required this.id,
      required this.name,
      required this.detail,
      required  this.room_name,
      required this.image,
      required this.room,
      required this.duration});

  // static Movies fromJson(Map<String, dynamic> json) => Movies(
  //       id: json['id'].toString(),
  //       name: json['name'],
  //       detail: json['details'],
  //       image:'https://encrypted-tbn1.gstatic.com/images?q=tbn:ANd9GcS6UUt_MkWP6z-tgH_tV1chYnr3_H_VhKIptsZP8QiMVwfLkzBB',// Api.webURL + '/images/' + json['image'],
  //       room: json['room'],
  //       duration: json['duration'],
  //     );
  static Movies fromJson(Map<String, dynamic> json) => Movies(
  id: json['id'].toString(),
  name: json['name']?.toString() ?? '',
  room_name: json['rooms']?['name']?.toString() ?? '',
  detail: json['details']?.toString() ?? '',
  image: Api.webURL + '/assets/uploads/movies/' + json['image'],
  room: json['room']?.toString() ?? '',
  duration: json['duration']?.toString() ?? '',
);


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'detail': detail,
      'image': image,
      'room': room,
      'duration': duration
    };
  }
}

import 'package:fuodz/utils/safe.dart';
class Hashtag {
  String name;
  int counter;

  Hashtag({
    required this.name,
    required this.counter,
  });

  factory Hashtag.fromJson(Map<String, dynamic> json) =>
      Hashtag(
        name: Safe.str(json["hashtag"]) ,
        counter: Safe.integer(json["counter"]) ,
      );

}

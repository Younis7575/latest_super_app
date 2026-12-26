import 'package:fuodz/utils/safe.dart';
class AddressComponent {
  String name;
  String shortName;

  AddressComponent({required this.name, required this.shortName});

  static AddressComponent fromJson(dynamic json) {
    return AddressComponent(name: Safe.str(json['long_name']), shortName: Safe.str(json['short_name']));
  }
}

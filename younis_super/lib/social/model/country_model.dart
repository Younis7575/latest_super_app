import 'package:fuodz/utils/safe.dart';
class CountryModel {
  int id = 0;
  String name = '';
  String iso3 = '';
  String iso2 = '';
  String phoneCode = '';
  String capital = '';
  String currency = '';

  CountryModel();

  factory CountryModel.fromJson(dynamic json) {
    CountryModel model = CountryModel();
    model.id = Safe.integer(json['id']);
    model.name = Safe.str(json['name']);
    model.iso3 = Safe.str(json['iso3']);
    model.iso2 = Safe.str(json['iso2']);
    model.phoneCode = Safe.str(json['phone_code']);
    model.capital = Safe.str(json['capital']);
    model.currency = Safe.str(json['currency']);

    return model;
  }
}

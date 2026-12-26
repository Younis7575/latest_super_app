import 'package:fuodz/utils/safe.dart';
class PackageModel {
  int id = 0;
  String name = '';
  double price = 0;
  int coin = 0;

  String inAppPurchaseIdIOS = '';
  String inAppPurchaseIdAndroid = '';

  PackageModel();

  factory PackageModel.fromJson(dynamic json) {
    PackageModel model = PackageModel();
    model.id = Safe.integer(json['id']);
    model.name = Safe.str(json['name']);
    model.price = Safe.dbl(json['price'].toString());
    model.coin = Safe.integer(json['coin']);

    model.inAppPurchaseIdIOS = Safe.str(json['in_app_purchase_id_ios']);
    model.inAppPurchaseIdAndroid = Safe.str(json['in_app_purchase_id_android']);

    return model;
  }
}

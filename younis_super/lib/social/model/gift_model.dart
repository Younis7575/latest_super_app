import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';

class GiftModel {
  int id;
  String name;
  String logo;
  int coins;

  GiftModel({
    required this.id,
    required this.name,
    required this.logo,
    required this.coins,
    // required this.subCategories,
  });

  factory GiftModel.fromJson(Map<String, dynamic> json) => GiftModel(
        id: Safe.integer(json["id"]),
        logo: Safe.str(json["imageUrl"]),
        name: Safe.str(json["name"]),
        coins: Safe.integer(json["coin"]),
      );
}

class ReceivedGiftModel {
  GiftModel giftDetail;
  User sender;

  ReceivedGiftModel({
    required this.giftDetail,
    required this.sender,

    // required this.subCategories,
  });

  factory ReceivedGiftModel.fromJson(Map<String, dynamic> json) =>
      ReceivedGiftModel(
        giftDetail: GiftModel.fromJson(Safe.map(json["giftDetail"])),
        sender: User.fromJson(Safe.map(json["senderDetail"])),
      );
}

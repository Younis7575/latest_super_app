import 'package:fuodz/utils/safe.dart';
class TvModel {
  int id = 0;
  int categoryId = 0;
  String name = '';
  String tvUrl = '';
  String image = '';
  String categoryName = '';
  String description = '';
  int isFav = 0;
  int isPaid = 0;
  int isLive = 0;

  int coinsNeededToUnlock = 0;
  int isSubscribed = 0;
  int totalViewer = 0;

  TvModel();

  factory TvModel.fromJson(dynamic json) {
    TvModel model = TvModel();
    model.id = Safe.integer(json['id']);
    model.name = Safe.str(json['name']);
    model.categoryId = Safe.integer(json['category_id']);
    model.tvUrl = Safe.str(json['tv_url']);
    model.image = Safe.str(json['imageUrl']);
    model.categoryName = Safe.str(json['categoryName']);
    model.description = Safe.str(json['description']);
    model.isFav = Safe.integer(json['is_favorite']);
    model.isPaid = Safe.integer(json['is_paid'] ?? 0);
    model.isLive = Safe.integer(json['is_live'] ?? 0);

    model.coinsNeededToUnlock = Safe.integer(json['paid_coin'] ?? 0);
    model.isSubscribed = Safe.integer(json['is_subscribed'] ?? 0);
    model.totalViewer = Safe.integer(json['currentViewer'] ?? 0);

    return model;
  }

  bool get isLocked {
    return isPaid == 1 && isSubscribed == 0;
  }

  bool get isLiveBroadcasting{
    return isLive == 1;
  }
}

// class MediaModel {
//   String? name;
//   String? image;
//   String? showTime;
//
//   MediaModel(this.name, this.image, this.showTime);
// }

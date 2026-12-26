import 'package:fuodz/utils/safe.dart';
class ReelMusicModel {
  int id;
  int categoryId;
  String name;
  String artists;
  int duration;
  String url;
  String thumbnail;
  int numberOfReelsMade;

  ReelMusicModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.artists,
    required this.url,
    required this.thumbnail,
    required this.numberOfReelsMade,
    required this.duration,
  });

  factory ReelMusicModel.fromJson(dynamic json) {
    ReelMusicModel model = ReelMusicModel(
      id: Safe.integer(json['id']),
      categoryId: Safe.integer(json['category_id']),
      name: Safe.str(json['name']),
      artists: Safe.str(json['artist']),
      url: Safe.str(json['audio_url']),
      thumbnail: Safe.str(json['image_url']),
      numberOfReelsMade: Safe.integer(json['numberOfReelsMade'] ?? 0),
      duration: Safe.integer(json['duration'] ?? 0),
    );

    return model;
  }
}

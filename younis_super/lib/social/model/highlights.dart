import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/social/model/story_model.dart';
import 'package:fuodz/social/util/time_convertor.dart';

class HighlightsModel {
  int id;
  int userId;

  String name;
  String coverImage;
  List<HighlightMediaModel> medias;

  HighlightsModel(
      {required this.id,
      required this.userId,
      required this.name,
      required this.coverImage,
      required this.medias});

  factory HighlightsModel.fromJson(Map<String, dynamic> json) =>
      HighlightsModel(
          id: Safe.integer(json["id"]),
          userId: Safe.integer(json["user_id"]),
          name: Safe.str(json["name"]),
          coverImage: Safe.str(json["imageUrl"]),
          medias: List<HighlightMediaModel>.from(Safe.list(json['highlightStory'])
              .map((x) => HighlightMediaModel.fromJson(Safe.map(x)))));
}

class HighlightMediaModel {
  int id;
  int highlightId;
  int storyId;

  String createdAt;
  StoryMediaModel story;

  HighlightMediaModel({
    required this.id,
    required this.highlightId,
    required this.storyId,
    required this.createdAt,
    required this.story,
  });

  factory HighlightMediaModel.fromJson(dynamic json) {
    HighlightMediaModel model = HighlightMediaModel(
        id: Safe.integer(json['id']),
        highlightId: Safe.integer(json['highlight_id']),
        storyId: Safe.integer(json['story_id']),
        createdAt: TimeAgo.timeAgoSinceDate(
            DateTime.fromMillisecondsSinceEpoch(Safe.integer(Safe.integer(json['created_at']) * 1000))
                .toUtc()),
        story: StoryMediaModel.fromJson(Safe.map(json['story'])));

    return model;
  }
}

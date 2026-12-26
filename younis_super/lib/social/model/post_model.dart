import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/social/helper/date_extension.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:fuodz/social/model/post_gallery.dart';
import '../screens/add_on/model/reel_music_model.dart';
import 'club_model.dart';

class PostModel {
  int id = 0;
  String title = '';

  late User user;
  int? competitionId = 0;

  int totalView = 0;
  int totalLike = 0;
  int totalComment = 0;
  int totalShare = 0;
  int isWinning = 0;
  bool isLike = false;
  bool isSaved = false;
  bool commentsEnabled = true;
  int type = 1;

  bool isReported = false;
  bool isSharePost = false;

  List<PostGallery> gallery = [];
  List<String> tags = [];
  List<MentionedUsers> mentionedUsers = [];

  ReelMusicModel? audio;
  ClubModel? club;

  String postTime = '';
  DateTime? createDate;
  PostModel? sharedPost;

  PostModel();

  factory PostModel.fromJson(dynamic json) {
    PostModel model = PostModel();
    model.id = Safe.integer(json['id']);
    model.title = Safe.str(json['title'] ?? 'No title');
    model.type = Safe.integer(json['type']);

    model.user = User.fromJson(Safe.map(json['user']));
    model.competitionId = json['competition_id'];
    model.totalView = Safe.integer(json['total_view'] ?? 0);
    model.totalLike = Safe.integer(json['total_like'] ?? 0);
    model.totalComment = Safe.integer(json['total_comment'] ?? 0);
    model.totalShare = Safe.integer(json['total_share'] ?? 0);
    model.isWinning = Safe.integer(json['is_winning'] ?? 0);

    model.isLike = json['is_like'] == 1;
    model.isReported = json['is_reported'] == 1;
    model.isSharePost = json['is_share_post'] == 1;
    model.isSaved = json['isFavorite'] == 1;
    model.commentsEnabled = json['is_comment_enable'] == 1;

    model.tags = [];
    if (json['hashtags'] != null && json['hashtags'].length > 0) {
      model.tags = List<String>.from(json['hashtags'].map((x) => '#$x'));
    }

    if (json['postGallary'] != null && json['postGallary'].length > 0) {
      model.gallery = List<PostGallery>.from(
          json['postGallary'].map((x) => PostGallery.fromJson(Safe.map(x))));
    }

    if (json['mentionUsers'] != null && json['mentionUsers'].length > 0) {
      model.mentionedUsers = List<MentionedUsers>.from(
          json['mentionUsers'].map((x) => MentionedUsers.fromJson(Safe.map(x))));
    }

    model.createDate = json['created_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(Safe.integer(json['created_at'] * 1000))
            .toUtc();

    model.postTime = model.createDate != null
        ? model.createDate!.getTimeAgo
        : justNowString.tr;
    model.audio =
        json['audio'] == null ? null : ReelMusicModel.fromJson(json['audio']);
    model.club = json['clubDetail'] == null
        ? null
        : ClubModel.fromJson(json['clubDetail']);
    model.sharedPost = json['originPost'] == null
        ? null
        : PostModel.fromJson(json['originPost']);

    return model;
  }

  bool get containVideoPost {
    return gallery.where((element) => element.isVideoPost).isNotEmpty;
  }

  bool get isMyPost {
    return user.id == AuthServices.currentUser!.id;
  }

  bool get isReel {
    return type == 4;
  }
}

class MentionedUsers {
  int id = 0;
  String name = '';

  MentionedUsers();

  factory MentionedUsers.fromJson(dynamic json) {
    MentionedUsers model = MentionedUsers();
    model.id = Safe.integer(json['user_id']);
    model.name = json['name'].toString().toLowerCase();
    return model;
  }
}

class PostInsight {
  int totalView;
  int totalImpression;
  int totalShare;

  int viewFromFollowers;
  int viewFromNonFollowers;
  int viewFromMale;
  int viewFromFemale;
  int viewFromOther;
  int viewFromGenderNotDisclosed;
  int viewFromCountryNotDisclosed;
  int viewFromProfileCategoryNotDisclosed;
  int viewFromAgeNotDisclosed;
  int profileViewFromPost;
  int followFromPost;

  PostInsight({
    required this.totalView,
    required this.totalImpression,
    required this.totalShare,
    required this.viewFromFollowers,
    required this.viewFromNonFollowers,
    required this.viewFromMale,
    required this.viewFromFemale,
    required this.viewFromOther,
    required this.viewFromGenderNotDisclosed,
    required this.viewFromCountryNotDisclosed,
    required this.viewFromProfileCategoryNotDisclosed,
    required this.viewFromAgeNotDisclosed,
    required this.profileViewFromPost,
    required this.followFromPost,
  });

  factory PostInsight.fromJson(dynamic json) => PostInsight(
      totalView: Safe.integer(json['total_view']),
      totalImpression: Safe.integer(json['total_impression']),
      totalShare: Safe.integer(json['total_share'] ?? 0),
      viewFromFollowers: Safe.integer(json['follower']),
      viewFromNonFollowers: Safe.integer(json['nonfollower']),
      viewFromMale: Safe.integer(json['male']),
      viewFromFemale: Safe.integer(json['female']),
      viewFromOther: Safe.integer(json['other']),
      viewFromGenderNotDisclosed: Safe.integer(json['gender_not_disclose']),
      viewFromCountryNotDisclosed: Safe.integer(json['country_not_disclose']),
      viewFromProfileCategoryNotDisclosed:
          Safe.integer(json['profile_category_type_not_disclose']),
      viewFromAgeNotDisclosed: Safe.integer(json['age_not_disclose']),
      profileViewFromPost: Safe.integer(json['profile_view']),
      followFromPost: Safe.integer(json['follow_by_post']));
}

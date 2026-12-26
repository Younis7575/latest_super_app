import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/social/helper/date_extension.dart';
import 'package:get/get.dart';

import '../helper/enum.dart';
import '../helper/localization_strings.dart';

class CommentModel {
  int id = 0;
  int? parentId;

  String comment = "";

  int userId = 0;
  String name = '';
  String? userPicture;
  String commentTime = '';
  User? user;
  CommentType type = CommentType.text; // text=1, image=2, video = 3, gif =4
  String filePath = '';
  int level = 1;
  bool isFavourite = false;
  List<CommentModel> replies = [];
  int currentPageForReplies = 1;
  int pendingReplies = 0;

  int totalReplies = 0;

  CommentModel();

  factory CommentModel.fromJson(dynamic json) {
    CommentModel model = CommentModel();
    model.id = Safe.integer(json['id'] ?? 0); // Default to 0 if 'id' is null
    model.parentId = json['parent_id'];

    model.comment = Safe.str(json['comment'] ??
        ''); // Default to an empty string if 'comment' is null
    model.userId = Safe.integer(json['user_id'] ?? 0); // Default to 0 if 'user_id' is null
    model.level = Safe.integer(json['level'] ?? 1); // Default to 1 if 'level' is null
    model.isFavourite = json['isLike'] == 1;

    // Comment replies
    model.totalReplies = Safe.integer(json['totalChildComment'] ?? 0);
    model.pendingReplies = Safe.integer(json['totalChildComment'] ?? 0);

    // Safely handle user object
    dynamic user = json['user'];
    if (user != null) {
      model.user = User.fromJson(user);
      model.name =
          Safe.str(user['name'] ?? ''); // Default to empty string if 'name' is null
      model.userPicture =
          user['photo'] ?? ''; // Default to empty string if 'photo' is null
    } else {
      model.user = null;
      model.name = ''; // Default to empty string if no user
      model.userPicture = ''; // Default to empty string if no user photo
    }

    // Determine comment type (text, image, video, gif)
    model.type = json['type'] == 4
        ? CommentType.gif
        : json['type'] == 3
            ? CommentType.video
            : json['type'] == 2
                ? CommentType.image
                : CommentType.text;

    model.filePath = Safe.str(json['filenameUrl'] ??
        ''); // Default to empty string if 'filenameUrl' is null

    // Safely handle created_at field
    if (json['created_at'] != null) {
      DateTime createDate =
          DateTime.fromMillisecondsSinceEpoch(Safe.integer(json['created_at'] * 1000))
              .toUtc();
      model.commentTime = createDate.getTimeAgo;
    } else {
      model.commentTime = ''; // Default to empty string if 'created_at' is null
    }

    return model;
  }

  factory CommentModel.fromNewMessage(CommentType type, User user,
      {required int id, String? comment, String? filePath}) {
    CommentModel model = CommentModel();
    model.id = id;
    model.type = type;
    model.comment = comment ?? '';
    model.filePath = filePath ?? '';

    model.userId = user.id;
    model.name = user.name;
    model.userPicture = user.photo;
    model.user = user;
    model.commentTime = justNowString.tr;

    return model;
  }

  bool get canReply {
    return level == 1;
  }

  get status => null;

  get result => null;

  int? get totalRows => null;

  int? get totalPage => null;

  int? get currentPage => null;

  bool? get morePage => null;

  get message => null;
}

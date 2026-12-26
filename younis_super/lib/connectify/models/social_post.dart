import 'package:fuodz/utils/safe.dart';
class SocialPost {
  List<PostData>? data;

  SocialPost({this.data});

  SocialPost.fromJson(Map<String, dynamic> json) {
    // The reels list comes in pages, the posts list does not.
    final dynamic raw = json['data'];
    final list = raw is Map ? raw['data'] : raw;
    if (list != null) {
      data = <PostData>[];
      list.forEach((v) {
        data!.add(new PostData.fromJson(Safe.map(v)));
      });
    }
  }

  // get comments => null;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PostData {
  int? id;
  String? userId;
  String? type;
  String? title;
  String? image;
  String? totalView;
  String? totalLike;
  String? totalComment;
  String? totalShare;
  String? status;
  String? createdAt;
  String? createdBy;
  String? updatedAt;
  Null? updatedBy;

  PostData(
      {this.id,
      this.userId,
      this.type,
      this.title,
      this.image,
      this.totalView,
      this.totalLike,
      this.totalComment,
      this.totalShare,
      this.status,
      this.createdAt,
      this.createdBy,
      this.updatedAt,
      this.updatedBy});

  PostData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'].toString();
    type = json['type'].toString();
    title = json['title'].toString();
    image = json['image'].toString();
    totalView = json['total_view'].toString();
    totalLike = json['total_like'].toString();
    totalComment = json['total_comment'].toString();
    totalShare = json['total_share'].toString();
    status = json['status'].toString();
    createdAt = json['created_at'].toString();
    createdBy = json['created_by'].toString();
    updatedAt = json['updated_at'].toString();
    updatedBy = json['updated_by'];
  }

  get comments => null;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['type'] = this.type;
    data['title'] = this.title;
    data['image'] = this.image;
    data['total_view'] = this.totalView;
    data['total_like'] = this.totalLike;
    data['total_comment'] = this.totalComment;
    data['total_share'] = this.totalShare;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['created_by'] = this.createdBy;
    data['updated_at'] = this.updatedAt;
    data['updated_by'] = this.updatedBy;
    return data;
  }
}

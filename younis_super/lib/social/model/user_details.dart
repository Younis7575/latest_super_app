// class Userdetails {
//   int? id;
//   String? name;
//   String? name;
//   String? image;
//   String? coverImage;
//   int? isReported;
//   String? picture;
//   String? coverImageUrl;
//   Null? userStory;
//   String? profileCategoryName;
//   int? isLike;
//
//   Userdetails(
//       {this.id,
//         this.name,
//         this.name,
//         this.image,
//         this.coverImage,
//         this.isReported,
//         this.photo,
//         this.coverImageUrl,
//         this.userStory,
//         this.profileCategoryName,
//         this.isLike});
//
//   Userdetails.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'];
//     name = json['name'];
//     image = json['image'];
//     coverImage = json['cover_image'];
//     isReported = json['is_reported'];
//     picture = json['photo'];
//     coverImageUrl = json['coverImageUrl'];
//     userStory = json['userStory'];
//     profileCategoryName = json['profileCategoryName'];
//     isLike = json['is_like'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['name'] = this.name;
//     data['name'] = this.name;
//     data['image'] = this.image;
//     data['cover_image'] = this.coverImage;
//     data['is_reported'] = this.isReported;
//     data['photo'] = this.photo;
//     data['coverImageUrl'] = this.coverImageUrl;
//     data['userStory'] = this.userStory;
//     data['profileCategoryName'] = this.profileCategoryName;
//     data['is_like'] = this.isLike;
//     return data;
//   }
// }
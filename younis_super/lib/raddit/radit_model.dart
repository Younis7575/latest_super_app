import 'package:fuodz/utils/safe.dart';
// // // lib/models/post_model.dart
// // class RaditPostModel {
// //   final String id;
// //   final String title;
// //   final String author;
// //   final String subreddit;
// //   final String content;
// //   final int upvotes;
// //   final int downvotes;
// //   final List<dynamic> comments;

// //   RaditPostModel({
// //     required this.id,
// //     required this.title,
// //     required this.author,
// //     required this.subreddit,
// //     required this.content,
// //     this.upvotes = 0,
// //     this.downvotes = 0,
// //     this.comments = const [],
// //   });

// //   factory RaditPostModel.fromJson(Map<String, dynamic> json) {
// //     return RaditPostModel(
// //       id: json['id'],
// //       title: json['title'],
// //       author: json['author'],
// //       subreddit: json['subreddit'],
// //       content: json['selftext'],
// //       upvotes: json['ups'],
// //       downvotes: json['downs'],
// //       comments: json['comments'] ?? [],
// //     );
// //   }
// // }

// // lib/models/post_model.dart
// class RaditPostModel {
//   final String id;
//   final String title;
//   final String author;
//   final String subreddit;
//   final String content;
//   int upvotes; // Remove 'final'
//   int downvotes; // Remove 'final'
//   final List<dynamic> comments;

//   RaditPostModel({
//     required this.id,
//     required this.title,
//     required this.author,
//     required this.subreddit,
//     required this.content,
//     this.upvotes = 0,
//     this.downvotes = 0,
//     this.comments = const [],
//   });

//   factory RaditPostModel.fromJson(Map<String, dynamic> json) {
//     return RaditPostModel(
//       id: json['id'],
//       title: json['title'],
//       author: json['author'],
//       subreddit: json['subreddit'],
//       content: json['selftext'],
//       upvotes: json['ups'] ?? 0,
//       downvotes: json['downs'] ?? 0,
//       comments: json['comments'] ?? [],
//     );
//   }

//   // Method to increment upvotes
//   void incrementUpvotes() {
//     upvotes++;
//   }

//   // Method to increment downvotes
//   void incrementDownvotes() {
//     downvotes++;
//   }
// }

// lib/raddit/radit_model.dart
class RaditPostModel {
  final String id;
  final String title;
  final String author;
  final String subreddit;
  final String content;
  final String? imageUrl; // Add image URL
  final String category; // Add category
  int upvotes;
  int downvotes;
  bool isUpvoted;
  bool isDownvoted;
  final List<dynamic> comments;
  final String authorPhoto;
  final DateTime? createdAt;

  RaditPostModel({
    required this.id,
    required this.title,
    required this.author,
    required this.subreddit,
    required this.content,
    this.imageUrl,
    this.authorPhoto = '',
    this.createdAt,
    required this.category,
    this.upvotes = 0,
    this.downvotes = 0,
    this.isUpvoted = false,
    this.isDownvoted = false,
    this.comments = const [],
  });

  factory RaditPostModel.fromServer(Map<String, dynamic> json, List<String> comments) {
    return RaditPostModel(
      id: '${json['tweetId']}',
      title: Safe.str(json['userLongName']),
      author: Safe.str(json['userShortName']),
      subreddit: '',
      content: Safe.str(json['description']),
      imageUrl: json['imageURL'],
      authorPhoto: json['userPhoto'] ?? '',
      createdAt: DateTime.tryParse('${json['timeString']}'),
      category: '',
      upvotes: json['numLikes'],
      downvotes: json['numDownvotes'],
      isUpvoted: json['isLiked'] == 1,
      isDownvoted: json['isDownvoted'] == 1,
      comments: comments,
    );
  }

  void setVote({required bool up, required bool down}) {
    upvotes += (up ? 1 : 0) - (isUpvoted ? 1 : 0);
    downvotes += (down ? 1 : 0) - (isDownvoted ? 1 : 0);
    isUpvoted = up;
    isDownvoted = down;
  }
}

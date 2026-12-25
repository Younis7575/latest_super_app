import 'package:fuodz/Twitter/post_api.dart';
import 'package:fuodz/insta/instagramPost.dart';

class InstagramModel {
  static final _api = PostApi('instagram');

  /// 0 when the server did not take it.
  Future<int> insertTweet(InstagramPost tweet) => _api.add(tweet.toMap());

  /// Sends what this user did with the post: like, repost, save.
  Future<int> updateTweet(InstagramPost tweet) => _api.mark(tweet.tweetId,
      liked: tweet.isLiked == 1,
      reposted: tweet.isRetweeted == 1,
      saved: tweet.isFavorited == 1);

  Future<int> deleteTweet(InstagramPost tweet) => _api.hide(tweet.tweetId);

  Future<List<InstagramPost>> getAllTweets() async =>
      (await _api.all()).map((e) => InstagramPost.fromMap(e)).toList();
}

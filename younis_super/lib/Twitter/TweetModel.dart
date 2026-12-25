import 'package:fuodz/Twitter/post_api.dart';
import 'package:fuodz/Twitter/Tweet.dart';

class TweetModel {
  static final _api = PostApi('twitter');

  /// 0 when the server did not take it.
  Future<int> insertTweet(Tweet tweet) => _api.add(tweet.toMap());

  /// Sends what this user did with the post: like, repost, save.
  Future<int> updateTweet(Tweet tweet) => _api.mark(tweet.tweetId,
      liked: tweet.isLiked == 1,
      reposted: tweet.isRetweeted == 1,
      saved: tweet.isFavorited == 1);

  Future<int> deleteTweet(Tweet tweet) => _api.hide(tweet.tweetId);

  Future<List<Tweet>> getAllTweets() async =>
      (await _api.all()).map((e) => Tweet.fromMap(e)).toList();
}

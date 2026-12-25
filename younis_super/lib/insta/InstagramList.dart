import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/insta/InstagramWidget.dart';
import 'package:fuodz/insta/instagramPost.dart'; 



class InstagramList extends StatelessWidget {
  final List<InstagramPost> tweets;
  final Function() loadTweets;

  InstagramList({
    required this.tweets,
    required this.loadTweets
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: List.generate(tweets.length, (index) {
        // Use placeholder data for all tweets
        return InstagramWidget(tweet: tweets[index], loadTweets: loadTweets,);
      }),
    );
  }
}
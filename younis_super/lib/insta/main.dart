import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/insta/CreateCommentPage.dart';
import 'package:fuodz/insta/CreateInstagram.dart';
import 'package:fuodz/insta/InstagramList.dart';
import 'package:fuodz/insta/InstagramModel.dart';
import 'package:fuodz/insta/instagramPost.dart';




class MyInstagramPage extends StatefulWidget {
        const MyInstagramPage(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  _MyInstagramPageState createState() => _MyInstagramPageState();
}

class _MyInstagramPageState extends State<MyInstagramPage> {
  List<InstagramPost> tweets = [];
  String searchTerm = '';
  bool isSearchBarVisible = false;

  @override
  void initState() {
    super.initState();
    loadTweets();
  }

  Future<void> loadTweets() async {
    InstagramModel tweetModel = InstagramModel();
    List<InstagramPost> loadedTweets = await tweetModel.getAllTweets();

    if(isSearchBarVisible){
      loadedTweets = getFilteredTweets(loadedTweets);
    }

    List<InstagramPost> favoritedTweets = [];
    List<InstagramPost> nonFavoritedTweets = [];

    for (var tweet in loadedTweets) {
      if (tweet.linkedTweetId == null){
        if (tweet.isFavorited == 1 ) {
          favoritedTweets.add(tweet);
        } else {
          nonFavoritedTweets.add(tweet);
        }
      }

    }

    List<InstagramPost> nonCommentTweets = [...favoritedTweets, ...nonFavoritedTweets];
    List<InstagramPost> comments = [];

    // Split tweets and comments based on linkedTweetId
    for (var tweet in loadedTweets) {
      if (tweet.linkedTweetId != null) {
        comments.add(tweet);
      }
    }

    // Insert comments after their linked tweets in the tweets list
    for (var comment in comments) {
      print("comment: $comment");
      int index = nonCommentTweets.indexWhere((tweet) => tweet.tweetId == comment.linkedTweetId);
      if (index != -1) {
        nonCommentTweets.insert(index + 1, comment);
      }
    }

    if (!mounted) return;
    setState(() {
      this.tweets = nonCommentTweets;
    });
  }

  void onSearchChanged(String value) {
    setState(() {
      searchTerm = value;
    });
    loadTweets();
  }

  void toggleSearchBar() {
    setState(() {
      isSearchBarVisible = !isSearchBarVisible;
      if (!isSearchBarVisible) {
        searchTerm = '';
      }
    });
    loadTweets();
  }

  List<InstagramPost> getFilteredTweets(List<InstagramPost> tweets) {
    return tweets.where((tweet) {
      // You can customize this logic based on your search requirements
      return tweet.description!.toLowerCase().contains(searchTerm.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: isSearchBarVisible
            ? TextField(
          onChanged: onSearchChanged,
            style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search posts...',
              hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
        )
            : Text('My Instagram',style: TextStyle(color: PaintColor.textColor),),
        actions: [
          IconButton(
            icon: Icon(isSearchBarVisible ? Icons.close : Icons.search),
            onPressed: toggleSearchBar,
          ),
          if (!isSearchBarVisible)
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateInstagramScreen(),
                ),
              ).then((value) {
                if (value == true) { 
                  loadTweets();
                }
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: InstagramList(tweets: tweets, loadTweets: loadTweets),
      ),
    );
  }
}


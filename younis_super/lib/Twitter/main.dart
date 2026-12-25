import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'CreateTweetPage.dart';
import 'Tweet.dart';
import 'TweetList.dart';
import 'TweetModel.dart';
import 'package:fuodz/client/models/vendor_type.dart';



class MyTwitterPage extends StatefulWidget {
        const MyTwitterPage(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  _MyTwitterPageState createState() => _MyTwitterPageState();
}

class _MyTwitterPageState extends State<MyTwitterPage> {
  List<Tweet> tweets = [];
  String searchTerm = '';
  bool isSearchBarVisible = false;

  @override
  void initState() {
    super.initState();
    loadTweets();
  }

  Future<void> loadTweets() async {
    TweetModel tweetModel = TweetModel();
    List<Tweet> loadedTweets = await tweetModel.getAllTweets();

    if(isSearchBarVisible){
      loadedTweets = getFilteredTweets(loadedTweets);
    }

    List<Tweet> favoritedTweets = [];
    List<Tweet> nonFavoritedTweets = [];

    for (var tweet in loadedTweets) {
      if (tweet.linkedTweetId == null){
        if (tweet.isFavorited == 1 ) {
          favoritedTweets.add(tweet);
        } else {
          nonFavoritedTweets.add(tweet);
        }
      }

    }

    List<Tweet> nonCommentTweets = [...favoritedTweets, ...nonFavoritedTweets];
    List<Tweet> comments = [];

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

  List<Tweet> getFilteredTweets(List<Tweet> tweets) {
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
            hintText: 'Search tweets...',
              hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
        )
            : Text('My Twitter',style: TextStyle(color: PaintColor.textColor),),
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
                  builder: (context) => CreateTweetPage(),
                ),
              ).then((value) {
                if (value == true) {
                  // Reload tweets if a new tweet is created
                  loadTweets();
                }
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: TweetList(tweets: tweets, loadTweets: loadTweets),
      ),
    );
  }
}


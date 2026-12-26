import 'package:fuodz/constants/ui_data/super_look.dart';
import 'dart:math';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/insta/CreateCommentPage.dart';
import 'package:fuodz/insta/InstagramModel.dart';
import 'package:fuodz/insta/instagramPost.dart';
 

class InstagramWidget extends StatefulWidget {
  final InstagramPost tweet;
  final Function() loadTweets;

  InstagramWidget({
    required this.tweet,
    required this.loadTweets
  });

  String calculateTimeInHours() {
    DateTime tweetTimestamp = DateTime.parse(tweet.timeString!);
    DateTime now = DateTime.now();
    Duration difference = now.difference(tweetTimestamp);
    int hoursDifference = difference.inHours;
    return '$hoursDifference h';
  }

  @override
  _TweetWidgetState createState() => _TweetWidgetState();
}


class _TweetWidgetState extends State<InstagramWidget> {

  void showHideTweetDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: PaintColor.bgColor,
          title: Text("Hide Post",style: TextStyle(color: PaintColor.textColor),),
          content: Text("Do you want to hide this post?",style: TextStyle(color: PaintColor.textColor),),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();  
              },
              child: Text("Cancel"),
             ),
            TextButton(
               onPressed: () async {
                InstagramModel tweetModel = InstagramModel();
                await tweetModel.deleteTweet(widget.tweet);
                await widget.loadTweets();
                Navigator.of(context).pop();  
              }, 
              child: Text("Hide",style: TextStyle(color: PaintColor.textColor),),
            ),
          ],
        );
      },
    );
  }

  String generateRandomDefaultImg(){
    return 'https://picsum.photos/seed/${widget.tweet.tweetId}/200/300';
  }

  @override
  Widget build(BuildContext context) {

    bool isLiked = widget.tweet.isLiked == 1;
    bool isRetweeted = widget.tweet.isRetweeted == 1;
    bool isFavorited = widget.tweet.isFavorited! == 1;

    return Row(
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // First Column: User Avatar
        // CircleAvatar(
        //   backgroundImage: NetworkImage(generateRandomDefaultImg()),
        //   radius: 30.0,
        // ),
        // SizedBox(width: 16.0),
        // Second Column: Tweet Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Text(
                  //   widget.tweet.userLongName!,
                  //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
                  // ),
                  Text(
                    "@" + widget.tweet.userShortName!,
                    style: TextStyle(fontSize: 16.0, color: Colors.grey),
                  ),
                  Text(
                    widget.calculateTimeInHours(),
                    style: TextStyle(color: Colors.grey, fontSize: 12.0),
                  ),
                  IconButton(
                    icon: Icon(Icons.expand_more,color: PaintColor.NeonOutline,),
                    onPressed: () {
                      showHideTweetDialog(); // Show the dialog when the button is clicked
                    },
                  ),
                ],
              ),
              SizedBox(height: 8.0),
              Column(
                children: [
                 Text(
                    widget.tweet.userLongName!,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
                  ),
                  Container(
                    width: double.infinity,
                    child: Text(
                      widget.tweet.description!,
                      style: TextStyle(fontSize: 16.0),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.0),
              // Conditionally show the image only if it exists
              if (widget.tweet.imageURL != null && widget.tweet.imageURL!.isNotEmpty)
                Image.network(
                  widget.tweet.imageURL!,
                  width: double.infinity,
                  height: 200.0,
                  fit: BoxFit.cover,
                ),
              SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.chat_bubble_outline,color: PaintColor.iconColor2,),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateInstagramCommentPage(tweet: widget.tweet),
                            ),
                          ).then((value) {
                            if (value == true) {
                              // Reload tweets if a new tweet is created
                              widget.loadTweets();
                            }
                          });
                        },
                      ),
                      Text('${widget.tweet.numComments}',),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isRetweeted ? Icons.repeat : Icons.repeat,
                          color: isRetweeted ? Colors.red :  PaintColor.iconColor2,
                        ),
                        onPressed: () async {
                          // Toggle like state
                          setState(() {
                            isRetweeted = !isRetweeted;
                            widget.tweet.isRetweeted = isRetweeted ? 1 : 0;
                            // Update like count in the tweet object
                            widget.tweet.numRetweets = widget.tweet.numRetweets!
                                + (isRetweeted? 1 : -1);
                          }); 
                              InstagramModel tweetModel = InstagramModel();
                          await tweetModel.updateTweet(widget.tweet);
                        },
                      ),
                      Text('${widget.tweet.numRetweets}'),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: isLiked ? Colors.red :   PaintColor.iconColor2,
                        ),
                        onPressed: () async {
                          // Toggle like state
                          setState(() {
                            isLiked = !isLiked;
                            widget.tweet.isLiked = isLiked ? 1 : 0;
                            // Update like count in the tweet object
                            widget.tweet.numLikes = widget.tweet.numLikes!
                                + (isLiked? 1 : -1);
                          }); 
                          InstagramModel tweetModel = InstagramModel();
                          await tweetModel.updateTweet(widget.tweet);
                        },
                      ),
                      Text('${widget.tweet.numLikes}'),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isFavorited ? Icons.bookmark : Icons.bookmark_border,
                          color: isFavorited ? SuperLook.green :  PaintColor.iconColor2,
                        ),
                        onPressed: () async {
                          // Toggle like state
                          setState(() {
                            isFavorited = !isFavorited;
                            // Update like count in the tweet object
                            widget.tweet.isFavorited = widget.tweet.isFavorited!
                                + (isFavorited? 1 : -1);
                          }); 
                             InstagramModel tweetModel = InstagramModel();
                          await tweetModel.updateTweet(widget.tweet);
                          widget.loadTweets();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

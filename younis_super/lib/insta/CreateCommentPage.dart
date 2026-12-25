import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_textfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/insta/instagramPost.dart';
import 'package:fuodz/insta/InstagramModel.dart';

 
class CreateInstagramCommentPage extends StatefulWidget {
  final InstagramPost tweet;

  CreateInstagramCommentPage({
    required this.tweet
  });

  @override
  _CreateInstagramCommentPageState createState() => _CreateInstagramCommentPageState();
}

class _CreateInstagramCommentPageState extends State<CreateInstagramCommentPage> {
  TextEditingController userShortNameController = TextEditingController();
  TextEditingController userLongNameController = TextEditingController();
  TextEditingController tweetTextController = TextEditingController();
  TextEditingController imageURLController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
         backgroundColor: PaintColor.appBarColor,
        title: Text('Create New Comment', style: TextStyle(color:   PaintColor.textColor,),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             SuperTextFormField(
              controller:userShortNameController,
              labelText: 'User Name',
            ), 
            SizedBox(height: 7,),
            //   SuperTextFormField(
            //   controller:userLongNameController,
            //   labelText: 'User Long Name',
            // ),
              SuperTextFormField(
              controller:tweetTextController,
              labelText: 'Write Comment',
            ), 
             SizedBox(height: 7,),
             SuperTextFormField(
              controller:imageURLController,
              labelText: 'Image URL (Optional)',
            ), 
             SizedBox(height: 7,),
            SizedBox(height: 16.0),
            SuperButton(
              onPressed: () async {
                InstagramPost newTweet = InstagramPost(
                  tweetId: DateTime.now().millisecondsSinceEpoch, // Assuming tweetId is auto-incremented in the database
                  linkedTweetId: widget.tweet.tweetId,
                  userShortName: userShortNameController.text,
                  userLongName: userLongNameController.text,
                  timeString: DateTime.now().toString(),
                  description: tweetTextController.text,
                  imageURL: imageURLController.text,
                  numComments: 0,
                  numRetweets: 0,
                  numLikes: 0,
                );

                // widget.tweet.numComments = widget.tweet.numComments! + 1;
 
                // InstagramModel InstagramModel = InstagramModel();
                // await InstagramModel.insertTweet(newTweet);
                // await InstagramModel.updateTweet(widget.tweet);
                 widget.tweet.numComments = widget.tweet.numComments! + 1;

                InstagramModel tweetModel = InstagramModel();
                if (await tweetModel.insertTweet(newTweet) == 0) return;

                // Notify the previous page that a new tweet is created
                if (mounted) Navigator.pop(context, true);
              },
              title:'Create Post',
            ),
          ],
        ),
      ),
    );
  }
}
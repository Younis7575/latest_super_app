import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_textfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/insta/InstagramModel.dart';
import 'package:fuodz/insta/instagramPost.dart';
 

class CreateInstagramScreen extends StatefulWidget {
  @override
  _CreateInstagramScreenState createState() => _CreateInstagramScreenState();
}

class _CreateInstagramScreenState extends State<CreateInstagramScreen> {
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
        title: Text('Create New Post',style: TextStyle(color: PaintColor.textColor),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SuperTextFormField(
              controller:userShortNameController,
              labelText: 'User Short Name',
            ),
            const SizedBox(height: 7,),
            SuperTextFormField(
              controller:userLongNameController,
              labelText: 'Post Title',
            ),
            const SizedBox(height: 7,),
             SuperTextFormField(
              controller:tweetTextController,
              labelText: 'Post Text',
            ),
            const SizedBox(height: 7,),
             SuperTextFormField(
              controller:imageURLController,
              labelText: 'Image URL (Optional)',
            ),
            const SizedBox(height: 7,), 
            SizedBox(height: 16.0),
            SuperButton(
              title: 'Create Post', 
              onPressed: () async {
                InstagramPost newTweet = InstagramPost(
                  tweetId: DateTime.now().millisecondsSinceEpoch, // Assuming tweetId is auto-incremented in the database
                  userShortName: userShortNameController.text,
                  userLongName: userLongNameController.text,
                  timeString: DateTime.now().toString(),
                  description: tweetTextController.text,
                  imageURL: imageURLController.text,
                  numComments: 0,
                  numRetweets: 0,
                  numLikes: 0,
                 );
            
                // InstagramModel InstagramModel = InstagramModel();
                // await InstagramModel.insertTweet(newTweet);
                 InstagramModel tweetModel = InstagramModel();
                if (await tweetModel.insertTweet(newTweet) == 0) return;
            
                // Notify the previous page that a new tweet is created
                if (mounted) Navigator.pop(context, true);
              },
              
            ),
            // ElevatedButton(
            //   onPressed: () async {
            //     Tweet newTweet = Tweet(
            //       tweetId: DateTime.now().millisecondsSinceEpoch, // Assuming tweetId is auto-incremented in the database
            //       userShortName: userShortNameController.text,
            //       userLongName: userLongNameController.text,
            //       timeString: DateTime.now().toString(),
            //       description: tweetTextController.text,
            //       imageURL: imageURLController.text,
            //       numComments: 0,
            //       numRetweets: 0,
            //       numLikes: 0,
            //     );

            //     InstagramModel InstagramModel = InstagramModel();
            //     await InstagramModel.insertTweet(newTweet);

            //     // Notify the previous page that a new tweet is created
            //     Navigator.pop(context, true);
            //   },
            //   child: Text('Create Post'),
            // ),
          ],
        ),
      ),
    );
  }
}
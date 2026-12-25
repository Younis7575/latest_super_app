
import 'package:fuodz/constants/keys.dart';
import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/live_television/services/tv_service.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:share_plus/share_plus.dart';

class TVVideoPlayerScreen extends StatefulWidget {
  final String videoId;

  TVVideoPlayerScreen({required this.videoId});

  @override
  _TVVideoPlayerScreenState createState() => _TVVideoPlayerScreenState();
}

class _TVVideoPlayerScreenState extends State<TVVideoPlayerScreen> {
  late YoutubePlayerController _controller;
  Future<String>? _videoTitle;
  late Future<List<Map<String, String>>> _comments;

  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );

    // Initialize video title and comments
    _videoTitle = TVService(apiKey: youtubeApiKey)
        .fetchVideoTitle(widget.videoId);

    _comments = TVService(apiKey: youtubeApiKey)
        .fetchComments(widget.videoId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _shareVideo() {
    final videoUrl = 'https://www.youtube.com/watch?v=${widget.videoId}';
    Share.share('Check out this video: $videoUrl');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'TV Player',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Column(
        children: [
          // Video Player
          YoutubePlayer(
            controller: _controller,
            showVideoProgressIndicator: true,
          ),

          // Video Title
          if (_videoTitle != null)
            FutureBuilder<String>(
              future: _videoTitle,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('No comments for this video', style: TextStyle(color: PaintColor.textColor)));
                } else {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      snapshot.data!,
                      style: TextStyle(
                        color: PaintColor.textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  );
                }
              },
            ),

          // Like and Share Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(
                  _isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                  color: _isLiked ? PaintColor.NeonSelect : PaintColor.iconColor2,
                ),
                onPressed: () {
                  setState(() {
                    _isLiked = !_isLiked;
                  });
                },
              ),
              IconButton(
                icon: Icon(Icons.share, color: PaintColor.iconColor2),
                onPressed: _shareVideo,
              ),
            ],
          ),

          // Display Comments
          FutureBuilder<List<Map<String, String>>>(
            future: _comments,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('No comments for this video', style: TextStyle(color: PaintColor.textColor)));
              } else {
                final comments = snapshot.data!;
                return Expanded(
                  child: ListView.builder(
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      return ListTile(
                        title: Text(
                          comment['author']!,
                          style: TextStyle(color: PaintColor.textColor),
                        ),
                        subtitle: Text(
                          comment['text']!,
                          style: TextStyle(color: PaintColor.textColor),
                        ),
                      );
                    },
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

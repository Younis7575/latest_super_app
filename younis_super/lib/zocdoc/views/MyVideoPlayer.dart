import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:video_player/video_player.dart';

class MyVideoPlayer extends StatefulWidget {
  final String url;
  final int type;

  MyVideoPlayer({Key? key, required this.url, required this.type})
      : super(key: key);

  @override
  State<MyVideoPlayer> createState() => _MyVideoPlayerState();
}

class _MyVideoPlayerState extends State<MyVideoPlayer> {
  late VideoPlayerController _controller;


  @override
  void initState() {
    super.initState();
    print("widget.url ${widget.url}");
    print("widget.type ${widget.type}");
    _controller = (widget.type == 1)
        ? VideoPlayerController.file(
            File(widget.url),
            videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
          )
        : VideoPlayerController.network(
            (widget.url),
            videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
          );

    _controller.addListener(() {
      setState(() {});
    });
    _controller.setLooping(true);
    _controller.initialize();
    _controller.play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BLACK,
      body: Center(
        child: _controller.value.isInitialized
            ? Stack(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _controller.value.isPlaying
                            ? _controller.pause()
                            : _controller.play();
                      });
                    },
                    child: AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                  Positioned(
                      bottom: 0,
                      width: MediaQuery.of(context).size.width,
                      child: VideoProgressIndicator(
                        _controller,
                        allowScrubbing: false,
                        colors: VideoProgressColors(
                            backgroundColor: Colors.blueGrey,
                            bufferedColor: Colors.blueGrey,
                            playedColor: Colors.blueAccent),
                      ))
                ],
              )
            : Container(
                height: 30,
                width: 30,
                child: CircularProgressIndicator(),
              ),
      ),
      floatingActionButton: Container(
        child: FloatingActionButton(
          onPressed: () {
            setState(() {
              _controller.value.isPlaying
                  ? _controller.pause()
                  : _controller.play();
            });
          },
          child: Icon(
            _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
        ),
      ),
    );
  }
}

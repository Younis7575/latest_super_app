import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/news/model/rssModel.dart';
import 'package:fuodz/news/pages/newView.dart';

class TextToSpeech extends StatefulWidget {
  final News data1;
  TextToSpeech(this.data1);
  _TextToSpeechState createState() => _TextToSpeechState();
}

class _TextToSpeechState extends State<TextToSpeech> {
  bool isPlaying = false;

  final FlutterTts flutterTts = FlutterTts();

  @override
  void dispose() {
    super.dispose();
    flutterTts.stop();
  }

  Future _speak(String text) async {
    if (text.isNotEmpty) {
      var result = await flutterTts.speak(text);
      await flutterTts.setLanguage("en-US");
      await flutterTts.setPitch(1.5);

      if (result == 1)
        setState(() {
          isPlaying = true;
        });
    }
  }

  Future _stop() async {
    var result = await flutterTts.stop();
    if (result == 1)
      setState(() {
        isPlaying = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Description',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
        centerTitle: true,
      ),
      body: 
          SingleChildScrollView(
            child: Container( 
              padding: EdgeInsets.all(10),
              child: Column(
                children: <Widget>[
                  CutCard(
                            painter: CustomLawyerCard(),
                    child: Container(
                      child: Padding(
                        padding: const EdgeInsets.all( 30),
                        child: CachedNetworkImage(
                          imageUrl: widget.data1.image!,
                          placeholder: (context, url) =>
                              Container(child: CircularProgressIndicator()),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      widget.data1.title!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(2.0),
                    child: Text(
                      widget.data1.text!,
                      textAlign: TextAlign.justify,
                      style: TextStyle(fontSize: 17,color: PaintColor.textColor),
                    ),
                  ),
                  playButton(context),
                ],
              ),
            ),
          ),
      
      floatingActionButton: FloatingActionButton.extended(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        backgroundColor: PaintColor.appBarColor,
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ViewNews(widget.data1.title!, widget.data1.url!),
              ));
        },
        label: Text('Read Me'),
        icon: Icon(Icons.bookmark),
      ),
    );
  }

  Widget playButton(BuildContext context) {
    return Container(
      child: Stack(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColor.primaryColor,
                width: 2,
              ),
            ),
            padding:
                const EdgeInsets.symmetric(vertical: 5.0, horizontal: 16.0),
            margin: const EdgeInsets.only(
                top: 30, left: 30.0, right: 30.0, bottom: 20.0),
            child: InkWell(
              onTap: () {
                setState(() {
                  isPlaying ? _stop() : _speak(widget.data1.text!);
                });
              },
              child: isPlaying
                  ? Icon(
                      Icons.stop,
                      size: 60,
                      color: AppColor.primaryColor,
                    )
                  : Icon(
                      Icons.play_arrow,
                      size: 60,
                      color: AppColor.primaryColor,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:developer';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../pages/bottombar_spotify.dart';
import '../pages/musicdetails.dart';
import '../spotify_controller/profile_controler.dart';
import '../widget/musicutils.dart';
// //import 'package:provider/provider.dart';

class MusicManager {
  late ConcatenatingAudioSource playlist;
  dynamic episodeDataList;
  BuildContext context;

  MusicManager(this.context);
  // CarouselController pageController = CarouselController();
  late ProgressIndicator prDialog;
  // late ProfileController profilecontroler;

/* Music */
  void setInitialMusic(
      int cPosition,
      dynamic contenttype,
      dynamic dataList,
      String audioId,
      dynamic callApi,
      dynamic isContinueWatching,
      int stoptime,
      String isBuy,
      int isPaid,
      String musicType,
      String artistId) async {
    dynamic songUrl, imageUrl, title;
    debugPrint("contenttype Value is == $contenttype");
    debugPrint("contenttype Value is isBuy == $isBuy");
    debugPrint("contenttype Value is isPaid == $isPaid");
    currentlyPlaying.value = audioPlayer;
    playlist = ConcatenatingAudioSource(children: []);
    episodeDataList = dataList.toList();
    for (int i = 0; i < (episodeDataList?.length ?? 0); i++) {
      if (episodeDataList?[i].music == null &&
          episodeDataList?[i].audio != null) {
        // Case where music is null
        songUrl = episodeDataList?[i].audio.toString() ?? "";
        imageUrl = episodeDataList?[i].image.toString() ?? "";
        title = episodeDataList?[i].name.toString() ?? "";
        debugPrint(
            "Case 1 - songUrl: $songUrl, imageUrl: $imageUrl, title: $title");
      } else {
        // Case where music is not null
        songUrl = episodeDataList?[i].music.toString() ?? "";
        imageUrl = episodeDataList?[i].portraitImg.toString() ?? "";
        title = episodeDataList?[i].title.toString() ?? "";
        debugPrint(
            "Case 2 - songUrl: $songUrl, imageUrl: $imageUrl, title: $title");
      }
      await playlist.add(
        buildAudioSource(
            // image: episodeDataList?[i].portraitImg.toString() ?? "",
            image: imageUrl,
            // audioUrl: episodeDataList?[i].music.toString() ?? "",
            audioUrl: songUrl,
            extraDetails: episodeDataList?[i].toMap() ?? {},
            episodeId: episodeDataList?[i].id.toString() ?? "",
            displaydiscription:
                episodeDataList?[i].description.toString() ?? "",
            // title: episodeDataList?[i].title.toString() ?? "",
            title: title,
            contentId: audioId,
            contentType: contenttype,
            isContinueWatching: isContinueWatching,
            musicType: musicType,
            artistID: artistId),
      );
    }

    try {
      log("Enter Try");
      log("playing      :=====================> ${audioPlayer.playing}");
      log("audioSource  :=====================> ${audioPlayer.audioSource?.sequence.length}");
      log("playlist     :=====================> ${playlist.length}");
      // Preloading audio is not currently supported on Linux.
      await audioPlayer.setAudioSource(playlist, initialIndex: cPosition);
      // if (isContinueWatching == true) {
      log("History Play");
      seek(Duration(milliseconds: stoptime));
      play();
      // } else {
      //   log("Simple Play");
      //   play();
      // }

      callApi();
    } catch (e) {
      log("Error loading audio source: $e");
    }
  }

  void play() async {
    audioPlayer.play();
  }

  void pause() {
    audioPlayer.pause();
  }

  void seek(Duration position) {
    audioPlayer.seek(position);
  }

  void dispose() {
    audioPlayer.dispose();
  }

  clearMusicPlayer() async {
    episodeDataList = [];
    playlist = ConcatenatingAudioSource(children: []);
    for (var i = 0; i < playlist.length; i++) {
      playlist.removeAt(i);
    }
    playlist.clear();
  }
}

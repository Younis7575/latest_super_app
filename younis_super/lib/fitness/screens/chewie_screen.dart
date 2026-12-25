// import 'package:chewie/chewie.dart';
import 'package:chewie/chewie.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/fitness_controller/ChewieController.dart';
import 'package:get/get.dart';

class ChewieScreen extends StatelessWidget {
  final String url;
  final String image;

  ChewieScreen(this.url, this.image);

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controller
    final ChewieVideoController controller = Get.put(ChewieVideoController(url));

    // Trigger the initialization of the video player
    controller.initializePlayer();

    return Scaffold(
      body: AspectRatio(
        aspectRatio: 12 / 7,
        child: Obx(() {
          // Observe the initialization state
          return controller.isInitialized.value
              ? Chewie(controller: controller.chewieController!)
              : Image.network(image, fit: BoxFit.cover, );
        }),
      ),
    );
  }
}

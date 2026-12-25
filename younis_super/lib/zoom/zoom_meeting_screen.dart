import 'package:fuodz/carlink/utils/light_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/zoom/zoom_controller.dart';
import 'package:fuodz/zoom/zoom_model.dart';
import 'package:get/get.dart'; 

class MeetingScreen extends StatelessWidget {
  final ZoomMeeting meeting;
  final ZoomController _zoomController = Get.find();

  MeetingScreen({required this.meeting});

  @override
  Widget build(BuildContext context) {
    return LightScaffold(
      appBar: AppBar(
        title: Text("Meeting Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Topic: ${meeting.topic}"),
            Text("Start Time: ${meeting.startTime}"),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                _zoomController.shareMeetingLink(meeting.joinUrl);
              },
              child: Text("Share Meeting Link"),
            ),
          ],
        ),
      ),
    );
  }
}
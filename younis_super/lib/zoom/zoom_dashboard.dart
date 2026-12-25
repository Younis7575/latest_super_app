import 'package:fuodz/carlink/utils/light_scaffold.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/zoom/zoom_controller.dart';
import 'package:fuodz/zoom/zoom_meeting_screen.dart';
import 'package:get/get.dart';

class ZoomDashboardScreen extends StatefulWidget {
  ZoomDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<ZoomDashboardScreen> createState() => _ZoomDashboardScreenState();
}

class _ZoomDashboardScreenState extends State<ZoomDashboardScreen> {
  final ZoomController _zoomController = Get.put(ZoomController());

  @override
  Widget build(BuildContext context) {
    return LightScaffold(
      appBar: AppBar(
        title: Text("Zoom Meeting Dashboard"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () async {
                var meeting = await _zoomController.createMeeting(
                  "New Meeting",
                  DateTime.now().add(Duration(minutes: 10)),
                );

                if (meeting != null) {
                  Get.to(() => MeetingScreen(meeting: meeting));
                }
              },
              child: Text("Create New Meeting"),
            ),
          ],
        ),
      ),
    );
  }
}

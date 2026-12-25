import 'package:fuodz/E-School/Controller/attendanceCubit.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:fuodz/E-School/ui/widgets/attendanceContainer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChildAttendanceScreen extends StatelessWidget {
  final int childId;
  const ChildAttendanceScreen({Key? key, required this.childId})
      : super(key: key);

  static Route route(RouteSettings routeSettings) {
   return CupertinoPageRoute(
      builder: (_) {
        Get.put(AttendanceController(StudentRepository())); 
        return ChildAttendanceScreen(
          childId: routeSettings.arguments as int,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AttendanceContainer(
        childId: childId,
      ),
    );
  }
}

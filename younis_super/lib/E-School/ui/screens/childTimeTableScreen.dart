
import 'package:fuodz/E-School/Controller/timeTableCubit.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:fuodz/E-School/ui/widgets/timetableContainer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChildTimeTableScreen extends StatelessWidget {
  final int childId;

  const ChildTimeTableScreen({Key? key, required this.childId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    final TimeTableController controller = Get.put(TimeTableController(StudentRepository()));

    controller.fetchStudentTimeTable(childId, useParentApi: true);

    return Scaffold(
      body: TimeTableContainer(
        childId: childId,
      ),
    );
  }

  static Route route(RouteSettings routeSettings) {
    return CupertinoPageRoute(
      builder: (_) => ChildTimeTableScreen(childId: routeSettings.arguments as int),
    );
  }
}

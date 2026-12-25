
import 'package:fuodz/E-School/Controller/resultsCubit.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:fuodz/E-School/ui/widgets/resultsContainer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChildResultsScreen extends StatelessWidget {
  final int childId;
  final List<Subject>? subjects;

  const ChildResultsScreen({
    Key? key,
    required this.childId,
    required this.subjects,
  }) : super(key: key);

  static Route route(RouteSettings routeSettings) {
    final arguments = routeSettings.arguments as Map<String, dynamic>;
    return CupertinoPageRoute(
      builder: (_) => ChildResultsScreen(
        childId: arguments['childId'],
        subjects: arguments['subjects'],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Create an instance of ResultsController and initialize it
    final ResultsController controller = Get.put(ResultsController(StudentRepository()));

    return Scaffold(
      body: Builder(builder: (_) {
        // Here you can use the reactive data from the controller if needed
        return ResultsContainer(
          childId: childId,
          subjects: subjects,
        );
      }),
    );
  }
}

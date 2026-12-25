// import 'package:fuodz/E-School/Controller/assignmentsCubit.dart';
// import 'package:fuodz/E-School/Controller/examsOnlineCubit.dart';
// import 'package:fuodz/E-School/Controller/resultsCubit.dart';
// import 'package:fuodz/E-School/data/models/subject.dart';
// import 'package:fuodz/E-School/utils/labelKeys.dart';
// import 'package:fuodz/E-School/utils/uiUtils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// //It must be child of AssignmentsCibit
// class AssignmentsSubjectContainer extends StatefulWidget {
//   final List<Subject> subjects;
//   final Function(int) onTapSubject;
//   final int selectedSubjectId;
//   final String cubitAndState;

//   const AssignmentsSubjectContainer({
//     Key? key,
//     required this.subjects,
//     required this.onTapSubject,
//     required this.selectedSubjectId,
//     required this.cubitAndState,
//   }) : super(key: key);

//   @override
//   State<AssignmentsSubjectContainer> createState() =>
//       _AssignmentsSubjectContainerState();
// }

// class _AssignmentsSubjectContainerState
//     extends State<AssignmentsSubjectContainer> {
//   late final ScrollController _scrollController = ScrollController();

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 40,
//       child: ListView.builder(
//         controller: _scrollController,
//         itemBuilder: (context, index) {
//           return GestureDetector(
//             onTap: () {
//               if (widget.cubitAndState == "onlineExam") {
//                 if (context.read<ExamsOnlineCubit>().state
//                     is ExamsOnlineFetchInProgress) {
//                   return;
//                 }
//               } else if (widget.cubitAndState == "onlineResult") {
//                 //change cubit later - according to Online Result
//                 if (context.read<ResultsCubit>().state
//                     is ResultsFetchInProgress) {
//                   return;
//                 }
//               } else {
//                 if (context.read<AssignmentsCubit>().state
//                     is AssignmentsFetchInProgress) {
//                   return;
//                 }
//               }

//               if (widget.subjects[index].id == widget.selectedSubjectId) {
//                 return;
//               }

//               final subjectIdIndex = widget.subjects.indexWhere(
//                 (element) => widget.subjects[index].id == element.id,
//               );

//               final selectedSubjectIdIndex = widget.subjects.indexWhere(
//                 (element) => widget.selectedSubjectId == element.id,
//               );

//               _scrollController.animateTo(
//                 _scrollController.offset +
//                     (subjectIdIndex > selectedSubjectIdIndex ? 1 : -1) *
//                         MediaQuery.of(context).size.width *
//                         (0.2),
//                 duration: const Duration(milliseconds: 300),
//                 curve: Curves.easeInOut,
//               );

//               widget.onTapSubject(widget.subjects[index].id);
//             },
//             child: Container(
//               margin: const EdgeInsetsDirectional.only(end: 20.0),
//               decoration: BoxDecoration(
//                 color: widget.selectedSubjectId == widget.subjects[index].id
//                     ? Theme.of(context).colorScheme.primary
//                     : Colors.transparent,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               padding: const EdgeInsets.symmetric(horizontal: 15),
//               alignment: Alignment.center,
//               child: Text(
//                 widget.subjects[index].id == 0
//                     ? UiUtils.getTranslatedLabel(context, allSubjectsKey)
//                     : widget.subjects[index].showType
//                         ? widget.subjects[index].subjectNameWithType
//                         : widget.subjects[index].name,
//                 style: TextStyle(
//                   color: widget.selectedSubjectId == widget.subjects[index].id
//                       ? Theme.of(context).scaffoldBackgroundColor
//                       : Theme.of(context).colorScheme.onBackground,
//                 ),
//               ),
//             ),
//           );
//         },
//         itemCount: widget.subjects.length,
//         scrollDirection: Axis.horizontal,
//         padding: EdgeInsets.symmetric(
//           horizontal: MediaQuery.of(context).size.width * (0.1),
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:fuodz/E-School/Controller/assignmentsCubit.dart';
import 'package:fuodz/E-School/Controller/examTabSelectionCubit.dart';
import 'package:fuodz/E-School/Controller/resultsCubit.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:get/get.dart';
class AssignmentsSubjectContainer extends StatefulWidget {
  final List<Subject> subjects;
  final Function(int) onTapSubject;
  final int selectedSubjectId;
  final String cubitAndState;

  const AssignmentsSubjectContainer({
    Key? key,
    required this.subjects,
    required this.onTapSubject,
    required this.selectedSubjectId,
    required this.cubitAndState,
  }) : super(key: key);

  @override
  State<AssignmentsSubjectContainer> createState() =>
      _AssignmentsSubjectContainerState();
}

class _AssignmentsSubjectContainerState
    extends State<AssignmentsSubjectContainer> {
  late final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Using Get.find() to get instances of the controllers
    final assignmentsController = Get.find<AssignmentsController>();
    final examsController = Get.find<ExamTabSelectionController>();
    final resultsController = Get.find<ResultsController>();

    return SizedBox(
      height: 40,
      child: ListView.builder(
        controller: _scrollController,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              // Handle the different states using GetX
              if (widget.cubitAndState == "onlineExam") {
                if (examsController.isLoading.value) {
                  return;
                }
              } else if (widget.cubitAndState == "onlineResult") {
                if (resultsController.isLoading.value) {
                  return;
                }
              } else {
                if (assignmentsController.isLoading.value) {
                  return;
                }
              }

              if (widget.subjects[index].id == widget.selectedSubjectId) {
                return;
              }

              final subjectIdIndex = widget.subjects.indexWhere(
                (element) => widget.subjects[index].id == element.id,
              );

              final selectedSubjectIdIndex = widget.subjects.indexWhere(
                (element) => widget.selectedSubjectId == element.id,
              );

              _scrollController.animateTo(
                _scrollController.offset +
                    (subjectIdIndex > selectedSubjectIdIndex ? 1 : -1) *
                        MediaQuery.of(context).size.width *
                        (0.2),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );

              widget.onTapSubject(widget.subjects[index].id);
            },
            child: Container(
              margin: const EdgeInsetsDirectional.only(end: 20.0),
              decoration: BoxDecoration(
                color: widget.selectedSubjectId == widget.subjects[index].id
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              child: Text(
                widget.subjects[index].id == 0
                    ? UiUtils.getTranslatedLabel(context, allSubjectsKey)
                    : widget.subjects[index].showType
                        ? widget.subjects[index].subjectNameWithType
                        : widget.subjects[index].name,
                style: TextStyle(
                  color: widget.selectedSubjectId == widget.subjects[index].id
                      ? Theme.of(context).scaffoldBackgroundColor
                      : Theme.of(context).colorScheme.onBackground,
                ),
              ),
            ),
          );
        },
        itemCount: widget.subjects.length,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * (0.1),
        ),
      ),
    );
  }
}

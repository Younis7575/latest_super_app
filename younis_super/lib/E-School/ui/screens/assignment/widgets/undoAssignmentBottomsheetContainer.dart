
import 'package:fuodz/E-School/Controller/undoAssignmentSubmissionCubit.dart';
import 'package:fuodz/E-School/ui/widgets/bottomsheetTopTitleAndCloseButton.dart';
import 'package:fuodz/E-School/ui/widgets/customRoundedButton.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UndoAssignmentBottomsheetContainer extends StatefulWidget {
  final int assignmentSubmissionId;
  
  const UndoAssignmentBottomsheetContainer({
    Key? key,
    required this.assignmentSubmissionId,
  }) : super(key: key);

  @override
  State<UndoAssignmentBottomsheetContainer> createState() =>
      _UndoAssignmentBottomsheetContainerState();
}

class _UndoAssignmentBottomsheetContainerState
    extends State<UndoAssignmentBottomsheetContainer> {
  late final Worker _worker =
      ever(Get.find<UndoAssignmentSubmissionController>().state, _onState);

  @override
  void initState() {
    super.initState();
    _worker;
  }

  @override
  void dispose() {
    _worker.dispose();
    super.dispose();
  }

  void _onState(UndoAssignmentSubmissionState state) {
    if (!mounted) return;
    if (state is UndoAssignmentSubmissionSuccess) {
      Navigator.of(context).pop({"error": false});
    } else if (state is UndoAssignmentSubmissionFailure) {
      Navigator.of(context).pop({"error": true, "message": state.errorMessage});
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UndoAssignmentSubmissionController>();

    return WillPopScope(
      onWillPop: () async {
        if (controller.state.value is UndoAssignmentSubmissionInProgress) {
          return false;
        }
        return true;
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.075,
          vertical: MediaQuery.of(context).size.height * 0.04,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(UiUtils.bottomSheetTopRadius),
            topRight: Radius.circular(UiUtils.bottomSheetTopRadius),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BottomsheetTopTitleAndCloseButton(
              onTapCloseButton: () {
                if (controller.state.value is UndoAssignmentSubmissionInProgress) {
                  return;
                }
                Navigator.of(context).pop();
              },
              titleKey: undoSubmissionKey,
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.0125,
            ),
            Text(
              UiUtils.getTranslatedLabel(context, undoSubmissionWarningKey),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.0,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.025,
            ),
            Obx(() {
              final state = controller.state.value;

              return CustomRoundedButton(
                onTap: () {
                  if (state is UndoAssignmentSubmissionInProgress) {
                    return;
                  }
                  controller.undoAssignmentSubmission(
                    assignmentSubmissionId: widget.assignmentSubmissionId,
                  );
                },
                height: 40,
                textSize: 16.0,
                widthPercentage: 0.45,
                titleColor: Theme.of(context).scaffoldBackgroundColor,
                backgroundColor: Theme.of(context).colorScheme.primary,
                buttonTitle: UiUtils.getTranslatedLabel(
                  context,
                  state is UndoAssignmentSubmissionInProgress
                      ? undoingKey
                      : undoKey,
                ),
                showBorder: false,
              );
            }),
          ],
        ),
      ),
    );
  }
}

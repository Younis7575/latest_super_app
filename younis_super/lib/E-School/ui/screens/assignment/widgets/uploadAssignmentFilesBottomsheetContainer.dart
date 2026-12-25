import 'package:dotted_border/dotted_border.dart';
import 'package:fuodz/E-School/Controller/uploadAssignmentCubit.dart';
import 'package:fuodz/E-School/data/models/assignment.dart';
import 'package:fuodz/E-School/ui/widgets/bottomsheetTopTitleAndCloseButton.dart';

import 'package:fuodz/E-School/ui/widgets/customRoundedButton.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UploadAssignmentFilesBottomsheetContainer extends StatefulWidget {
  final Assignment assignment;

  const UploadAssignmentFilesBottomsheetContainer({
    Key? key,
    required this.assignment,
  }) : super(key: key);

  @override
  State<UploadAssignmentFilesBottomsheetContainer> createState() =>
      _UploadAssignmentFilesBottomsheetContainerState();
}

class _UploadAssignmentFilesBottomsheetContainerState
    extends State<UploadAssignmentFilesBottomsheetContainer> {
  List<PlatformFile> uploadedFiles = [];

  late final Worker _worker =
      ever(Get.find<UploadAssignmentController>().state, _onState);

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

  void _onState(UploadAssignmentState state) {
    if (!mounted) return;
    if (state is UploadAssignmentFetchSuccess) {
      Navigator.of(context).pop({
        "error": false,
        "assignmentSubmission": state.assignmentSubmission,
      });
    } else if (state is UploadAssignmentFailure) {
      Navigator.of(context).pop({"error": true, "message": state.errorMessage});
    }
  }

  // The system's file picker needs no storage permission.
  Future<void> _addFiles() async {
    if (Get.find<UploadAssignmentController>().state.value
        is UploadAssignmentInProgress) {
      return;
    }
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      // What our server takes.
      allowedExtensions: const [
        'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', //
        'jpg', 'jpeg', 'png', 'webp',
      ],
    );
    if (result != null && mounted) {
      setState(() {
        uploadedFiles.addAll(result.files.where((file) => file.path != null));
      });
    }
  }

  Widget _buildUploadedFileContainer(int fileIndex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Theme.of(context).colorScheme.background,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10.0),
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Row(
            children: [
              SizedBox(
                width: boxConstraints.maxWidth * (0.75),
                child: Text(
                  uploadedFiles[fileIndex].name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  final controller = Get.find<UploadAssignmentController>();

                  if (controller.state.value is UploadAssignmentInProgress) {
                    return;
                  }

                  setState(() {
                    uploadedFiles.removeAt(fileIndex);
                  });
                },
                icon: const Icon(Icons.close),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UploadAssignmentController>();

    return WillPopScope(
      onWillPop: () async {
        if (controller.state.value is UploadAssignmentInProgress) {
          controller.cancelUploadAssignmentProcess();
        }
        return true;
      },
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width * 0.075,
            vertical: MediaQuery.of(context).size.height * 0.04,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BottomsheetTopTitleAndCloseButton(
                onTapCloseButton: () {
                  if (controller.state.value is UploadAssignmentInProgress) {
                    controller.cancelUploadAssignmentProcess();
                  }
                  Navigator.of(context).pop();
                },
                titleKey: uploadFilesKey,
              ),
              uploadedFiles.isNotEmpty
                    ? Text(
                        UiUtils.getTranslatedLabel(
                          context,
                          assignmentSubmissionDisclaimerKey,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : const SizedBox(),
              SizedBox(
                height: uploadedFiles.isNotEmpty
                    ? MediaQuery.of(context).size.height * 0.025
                    : 0,
              ),
              InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () async {
                  // Call the method to add files
                  _addFiles();
                },
                child: DottedBorder(
                  borderType: BorderType.RRect,
                  dashPattern: const [10, 10],
                  radius: const Radius.circular(15.0),
                  color: Theme.of(context)
                      .colorScheme
                      .onBackground
                      .withOpacity(0.3),
                  child: Container(
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: MediaQuery.of(context).size.height * 0.05,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).colorScheme.primary,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 15,
                                offset: const Offset(0, 1.5),
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.3),
                              )
                            ],
                          ),
                          width: 25,
                          height: 25,
                          child: Icon(
                            Icons.add,
                            size: 15,
                            color: Theme.of(context).scaffoldBackgroundColor,
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.05,
                        ),
                        Text(
                          UiUtils.getTranslatedLabel(context, addFilesKey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.025,
              ),
              Column(
                  children: List.generate(uploadedFiles.length, (index) => index)
                      .map((fileIndex) => _buildUploadedFileContainer(fileIndex))
                      .toList(),
                ),
              uploadedFiles.isEmpty
                  ? const SizedBox()
                  : SizedBox(
                      height: MediaQuery.of(context).size.height * 0.025,
                    ),
              if (uploadedFiles.isNotEmpty)
                Obx(() {
                  final state = controller.state.value;
                  return CustomRoundedButton(
                    onTap: () {
                      if (controller.state.value is UploadAssignmentInProgress) {
                        return;
                      }
                      controller.uploadAssignment(
                        assignmentId: widget.assignment.id,
                        filePaths: uploadedFiles
                            .map((file) => file.path!)
                            .toList(),
                      );
                    },
                    height: 40,
                    widthPercentage: state is UploadAssignmentInProgress ? 0.65 : 0.35,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    buttonTitle: state is UploadAssignmentInProgress
                        ? "${UiUtils.getTranslatedLabel(context, submittingKey)} (${state.uploadedProgress.toStringAsFixed(2)})%"
                        : UiUtils.getTranslatedLabel(
                            context,
                            submitKey,
                          ),
                    showBorder: false,
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

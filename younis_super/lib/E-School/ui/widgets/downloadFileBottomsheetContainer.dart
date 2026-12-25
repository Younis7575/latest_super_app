import 'package:flutter/material.dart';
import 'package:fuodz/E-School/Controller/downloadFileCubit.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/studyMaterial.dart';
import 'package:fuodz/E-School/ui/widgets/bottomsheetTopTitleAndCloseButton.dart';
import 'package:fuodz/E-School/ui/widgets/customRoundedButton.dart';

class DownloadFileBottomsheetContainer extends StatefulWidget {
  final StudyMaterial studyMaterial;
  final bool storeInExternalStorage;

  const DownloadFileBottomsheetContainer({
    Key? key,
    required this.studyMaterial,
    required this.storeInExternalStorage,
  }) : super(key: key);

  @override
  State<DownloadFileBottomsheetContainer> createState() =>
      _DownloadFileBottomsheetContainerState();
}

class _DownloadFileBottomsheetContainerState
    extends State<DownloadFileBottomsheetContainer> {
  final DownloadFileController controller = Get.find<DownloadFileController>();
  late final Worker _worker = ever(controller.state, _onState);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      _worker;
      controller.downloadFile(
        widget.studyMaterial,
        widget.storeInExternalStorage,
      );
    });
  }

  @override
  void dispose() {
    _worker.dispose();
    super.dispose();
  }

  void _onState(DownloadFileState state) {
    if (!mounted) return;
    if (state is DownloadFileSuccess) {
      Navigator.of(context)
          .pop({"error": false, "filePath": state.downloadedFileUrl});
    } else if (state is DownloadFileFailure) {
      Navigator.of(context).pop({"error": true, "message": state.errorMessage});
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (controller.state.value is DownloadFileInProgress) {
          controller.cancelDownloadProcess();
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
                if (controller.state.value is DownloadFileInProgress) {
                  controller.cancelDownloadProcess();
                }
                Navigator.of(context).pop();
              },
              titleKey: fileDownloadingKey,
            ),
            Text(
              widget.studyMaterial.fileName,
              style: TextStyle(
                fontSize: 18.0,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.0125),
            Obx(() {
              final state = controller.state.value;
              if (state is DownloadFileInProgress) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 6,
                      child: LayoutBuilder(
                        builder: (context, boxConstraints) {
                          return Stack(
                            children: [
                              _buildProgressContainer(
                                width: boxConstraints.maxWidth,
                                color: Theme.of(context).colorScheme.onBackground.withOpacity(0.5),
                              ),
                              _buildProgressContainer(
                                width: boxConstraints.maxWidth * state.uploadedPercentage * 0.01,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text("${state.uploadedPercentage.toStringAsFixed(2)} %"),
                  ],
                );
              }
              return const SizedBox();
            }),
            SizedBox(height: MediaQuery.of(context).size.height * 0.025),
            CustomRoundedButton(
              onTap: () {
                controller.cancelDownloadProcess();
                Navigator.of(context).pop();
              },
              height: 40,
              textSize: 16.0,
              widthPercentage: 0.35,
              titleColor: Theme.of(context).scaffoldBackgroundColor,
              backgroundColor: Theme.of(context).colorScheme.primary,
              buttonTitle: UiUtils.getTranslatedLabel(context, cancelKey),
              showBorder: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressContainer({
    required double width,
    required Color color,
  }) {
    return Container(
      width: width,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3.0)),
    );
  }
}

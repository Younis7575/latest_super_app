import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import 'package:fuodz/E-School/Controller/appConfigurationCubit.dart';

import 'package:fuodz/E-School/data/models/examsOnline.dart';

import 'package:fuodz/E-School/ui/screens/exam/onlineExam/cubits/examOnlineCubit.dart';
import 'package:fuodz/E-School/ui/widgets/customRoundedButton.dart';

import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';

class ExamOnlineKeyBottomsheetContainer extends StatefulWidget {
  final ExamsOnline exam;
  final Function navigateToExamScreen;
  const ExamOnlineKeyBottomsheetContainer({
    Key? key,
    required this.exam,
    required this.navigateToExamScreen,
  }) : super(key: key);

  @override
  ExamOnlineKeyBottomsheetContainerState createState() =>
      ExamOnlineKeyBottomsheetContainerState();
}

class ExamOnlineKeyBottomsheetContainerState
    extends State<ExamOnlineKeyBottomsheetContainer> {
  late TextEditingController textEditingController = TextEditingController();

  late String errorMessage = "";

  late bool rulesAccepted = false;
  final ExamOnlineController controller = Get.find();

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final examKey = int.tryParse(textEditingController.text.trim());
    if (!rulesAccepted || examKey == null) {
      setState(() {
        errorMessage = UiUtils.getTranslatedLabel(
          context,
          rulesAccepted ? enterValidExamKey : pleaseAcceptExamRulesKey,
        );
      });
      return;
    }
    // The key is compared on the server, which also starts the clock.
    final error =
        await controller.startExam(exam: widget.exam, examKey: examKey);
    if (!mounted) return;
    if (error == null) {
      widget.navigateToExamScreen();
    } else {
      setState(() {
        errorMessage = UiUtils.getErrorMessageFromErrorCode(context, error);
      });
    }
  }

  final double horizontalPaddingPercentage = 0.125;

  Widget _buildAcceptRulesContainer() {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal:
            MediaQuery.of(context).size.width * horizontalPaddingPercentage,
        vertical: 10.0,
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          2.sizedBoxWidth,
          InkWell(
            onTap: () {
              setState(() {
                rulesAccepted = !rulesAccepted;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: rulesAccepted
                    ? UiUtils.getColorScheme(context).primary
                    : Colors.transparent,
                border: Border.all(
                  width: 1.5,
                  color: rulesAccepted
                      ? UiUtils.getColorScheme(context).primary
                      : UiUtils.getColorScheme(context).secondary,
                ),
              ),
              child: rulesAccepted
                  ? Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.background,
                      size: 15.0,
                    )
                  : const SizedBox(),
            ),
          ),
          10.sizedBoxWidth,
          Text(
            UiUtils.getTranslatedLabel(context, iAgreeWithExamRulesKey),
            style: TextStyle(
              color: UiUtils.getColorScheme(context).secondary,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width * (0.127),
      ),
      child: Divider(
        color: UiUtils.getColorScheme(context).secondary,
      ),
    );
  }

  Widget _buildExamRules() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width * (0.1),
      ),
      child: Html(
        data: Get.find<AppConfigurationController>().fetchExamRules(),
        shrinkWrap: true,
      ),
    );
  }

  Widget _buildExamKeyTextFieldContainer() {
    return Container(
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(
        horizontal:
            MediaQuery.of(context).size.width * horizontalPaddingPercentage,
      ),
      padding: const EdgeInsetsDirectional.only(start: 20.0),
      height: 55.0,
      decoration: BoxDecoration(
        border: Border.all(
          color: UiUtils.getColorScheme(context).background,
        ),
        borderRadius: BorderRadius.circular(10.0),
        color: UiUtils.getColorScheme(context).background,
      ),
      child: TextField(
        controller: textEditingController,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: UiUtils.getColorScheme(context).onSecondary,
        ),
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: UiUtils.getTranslatedLabel(context, enterExamKey),
          hintStyle: TextStyle(color: Theme.of(context).hintColor),
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildSelectedExamDetails() {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(top: 20),
      margin: EdgeInsets.symmetric(
        horizontal:
            MediaQuery.of(context).size.width * horizontalPaddingPercentage,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.exam.subject.showType
                ? widget.exam.subject.subjectNameWithType
                : widget.exam.subject.name,
            style: TextStyle(
              color: UiUtils.getColorScheme(context).secondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(
            height: 5.0,
          ),
          Text(
            widget.exam.title,
            style: TextStyle(
              color: UiUtils.getColorScheme(context).onSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        if (controller.isLoading.value) {
          return Future.value(false);
        }
        return Future.value(true);
      },
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * (0.95),
        ),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20.0),
            topRight: Radius.circular(20.0),
          ),
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(10.0),
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            onPressed: () {
                              if (!controller.isLoading.value) {
                                Navigator.of(context).pop();
                              }
                            },
                            icon: Icon(
                              Icons.close,
                              size: 28.0,
                              color: UiUtils.getColorScheme(context).secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _buildSelectedExamDetails(),
                  ],
                ),
                _buildDivider(),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.width * (0.127),
                    ),
                    child: Text(
                      UiUtils.getTranslatedLabel(context, examRulesKey),
                      style: TextStyle(
                        color: UiUtils.getColorScheme(context).secondary,
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                _buildExamRules(),
                _buildDivider(),
                _buildAcceptRulesContainer(),
                SizedBox(
                  height: MediaQuery.of(context).size.height * (0.0125),
                ),
                _buildExamKeyTextFieldContainer(),
                SizedBox(
                  height: MediaQuery.of(context).size.height * (0.0125),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: errorMessage.isEmpty
                      ? 20.sizedBoxHeight
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            errorMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: UiUtils.getColorScheme(context).error,
                            ),
                          ),
                        ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height *
                      (errorMessage.isEmpty ? 0 : 0.02),
                ),
                //show submit button
                Obx(
                  () {
                    final isLoading = controller.isLoading.value;
                    return CustomRoundedButton(
                      onTap: isLoading
                          ? () {}
                          : () {
                              FocusScope.of(context).unfocus();
                              _start();
                            },
                      textSize: 18.0,
                      widthPercentage: 0.75,
                      titleColor: Theme.of(context).scaffoldBackgroundColor,
                      backgroundColor: UiUtils.getColorScheme(context).primary,
                      buttonTitle: UiUtils.getTranslatedLabel(
                        context,
                        isLoading ? submittingKey : submitKey,
                      ),
                      showBorder: false,
                    );
                  },
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * (0.02),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

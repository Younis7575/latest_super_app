import 'dart:async';
import 'dart:io';

import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/ui/screens/home/homeScreen.dart';
import 'package:fuodz/E-School/ui/widgets/customRoundedButton.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';

import 'package:fuodz/E-School/ui/screens/exam/onlineExam/cubits/examOnlineCubit.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/widgets/examQuestionStatusBottomSheetContainer.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/widgets/examTimerContainer.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/widgets/optionContainer.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/widgets/questionContainer.dart';

import 'package:fuodz/E-School/ui/widgets/customBackButton.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';

import 'package:fuodz/E-School/data/models/examsOnline.dart';

class ExamOnlineScreen extends StatefulWidget {
  final ExamsOnline exam;
  const ExamOnlineScreen({Key? key, required this.exam}) : super(key: key);

  @override
  ExamOnlineScreenState createState() => ExamOnlineScreenState();
  static Route route(RouteSettings routeSettings) {
    final arguments = routeSettings.arguments as Map<String, dynamic>;
    return CupertinoPageRoute(
      builder: (_) => ExamOnlineScreen(
        exam: arguments['exam'],
      ),
    );
  }
}

class ExamOnlineScreenState extends State<ExamOnlineScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ExamTimerContainerState> timerKey =
      GlobalKey<ExamTimerContainerState>();
  late PageController pageController = PageController();

  bool isExitDialogOpen = false;
  bool isExamQuestionStatusBottomsheetOpen = false;
  bool isExamCompleted = false;
  bool isSubmissionInProgress = false;

  int currentQuestionIndex = 0;
  Map<int, List<int>> selectedAnswersWithQuestionId = {};

  Timer? canGiveExamAgainTimer;
  bool canGiveExamAgain = true;

  int canGiveExamAgainTimeInSeconds = 5;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      timerKey.currentState?.startTimer();
    });

    WakelockPlus.enable();

    WidgetsBinding.instance.addObserver(this);

    // if (Platform.isAndroid) {
    //   FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    // }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    canGiveExamAgainTimer?.cancel();
    WakelockPlus.disable();
    // if (Platform.isAndroid) {
    //   FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
    // }
    super.dispose();
  }

  void setCanGiveExamTimer() {
    canGiveExamAgainTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (canGiveExamAgainTimeInSeconds == 0) {
        timer.cancel();

        //can give exam again false
        canGiveExamAgain = false;

        //show exam complete
        if (!isExamCompleted) submitAnswers();
        //submit only if not submitted before
      } else {
        canGiveExamAgainTimeInSeconds--;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      setCanGiveExamTimer();
    } else if (state == AppLifecycleState.resumed) {
      canGiveExamAgainTimer?.cancel();
      //if user can give exam again
      if (canGiveExamAgain) {
        canGiveExamAgainTimeInSeconds = 5;
      }
    }
  }

  Future<bool> onBackPress() {
    if (!isExamCompleted && !isSubmissionInProgress) {
      isExitDialogOpen = true;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            UiUtils.getTranslatedLabel(context, quitExamKey),
          ),
          actions: [
            CupertinoButton(
              child: Text(
                UiUtils.getTranslatedLabel(context, yesKey),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await submitAnswers(quit: true);
              },
            ),
            CupertinoButton(
              child: Text(
                UiUtils.getTranslatedLabel(context, noKey),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ).then((value) {
        isExitDialogOpen = false;
      });
    }
    return Future.value(false);
  }

  Widget buildOnlineExamAppbar(BuildContext context) {
    return ScreenTopBackgroundContainer(
      heightPercentage: UiUtils.appBarMediumtHeightPercentage,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomBackButton(onTap: onBackPress),
          Align(
            alignment: Alignment.topCenter,
            child: Text(
              widget.exam.subject.showType
                  ? widget.exam.subject.subjectNameWithType
                  : widget.exam.subject.name,
              style: TextStyle(
                color: Theme.of(context).scaffoldBackgroundColor,
                fontSize: UiUtils.screenTitleFontSize,
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 25.0),
              child: ExamTimerContainer(
                navigateToResultScreen: finishExamOnline,
                examDurationInSeconds:
                    Get.find<ExamOnlineController>().secondsLeft,
                key: timerKey,
              ),
            ),
          ),
          Align(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.exam.title,
                  style: TextStyle(
                    color: UiUtils.getColorScheme(context).background,
                    fontSize: UiUtils.screenSubTitleFontSize,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: UiUtils.getColorScheme(context).background,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Text(
                  "${widget.exam.totalMarks} ${UiUtils.getTranslatedLabel(context, marksKey)}",
                  style: TextStyle(
                    color: UiUtils.getColorScheme(context).background,
                    fontSize: UiUtils.screenSubTitleFontSize,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void showExamQuestionStatusBottomSheet() {
    isExamQuestionStatusBottomsheetOpen = true;
    showModalBottomSheet(
      isScrollControlled: true,
      elevation: 5.0,
      context: context,
      isDismissible: !isSubmissionInProgress,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25.0),
          topRight: Radius.circular(25.0),
        ),
      ),
      builder: (context) {
        return ExamQuestionStatusBottomSheetContainer(
          navigateToResultScreen: finishExamOnline,
          pageController: pageController,
        );
      },
    ).then((_) => isExamQuestionStatusBottomsheetOpen = false);
  }

  Future<void> submitAnswers({bool quit = false}) async {
    if (isSubmissionInProgress || isExamCompleted) {
      return;
    }
    final ExamOnlineController controller = Get.find<ExamOnlineController>();
    controller.getQuestions().forEach((element) {
      selectedAnswersWithQuestionId[element.id!] =
          element.submittedAnswerId ?? [0];
    });
    setState(() => isSubmissionInProgress = true);
    final error = await controller.setExamOnlineAnswers(
      examId: widget.exam.id,
      selectedAnswersWithQuestionId: selectedAnswersWithQuestionId,
    );
    if (!mounted) return;
    setState(() {
      isSubmissionInProgress = false;
      isExamCompleted = error == null;
    });
    if (error == null) {
      timerKey.currentState?.cancelTimer();
    } else {
      UiUtils.showCustomSnackBar(
        context: context,
        errorMessage: UiUtils.getErrorMessageFromErrorCode(context, error),
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    }
    if (quit) {
      Navigator.of(context).pop();
    }
  }

  void finishExamOnline() {
    if (isExamQuestionStatusBottomsheetOpen && !isSubmissionInProgress) {
      Navigator.of(context).pop();
    }
    if (isExitDialogOpen) {
      Navigator.of(context).pop();
    }
    if (!isExamCompleted) {
      submitAnswers();
    }
  }

  Widget buildBottomButton() {
    return Container(
      width: MediaQuery.of(context).size.width * (0.345),
      height: MediaQuery.of(context).size.height * (0.045),
      decoration: BoxDecoration(
        color: UiUtils.getColorScheme(context).primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: IconButton(
        onPressed: () {
          showExamQuestionStatusBottomSheet();
        },
        padding: EdgeInsets.zero,
        color: UiUtils.getColorScheme(context).background,
        highlightColor: Colors.transparent,
        icon: const Icon(
          Icons.keyboard_arrow_up_rounded,
          size: 30,
        ),
      ),
    );
  }

  void submitAnswer(List<int> submittedAnswerIds) {
    final ExamOnlineController controller = Get.find<ExamOnlineController>();

    controller.updateQuestionWithAnswer(
      controller.getQuestions()[currentQuestionIndex].id!,
      submittedAnswerIds,
    );
  }

  Widget buildPageView() {
    // Get the instance of the ExamOnlineController
    final ExamOnlineController controller = Get.find<ExamOnlineController>();

    return Obx(() {
      if (controller.questions.isNotEmpty) {
        return PageView.builder(
          onPageChanged: (index) {
            currentQuestionIndex = index;
                    // Notify the widget to rebuild
            setState(() {});
          },
          controller: pageController,
          itemCount: controller.questions.length,
          itemBuilder: (context, index) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                top: UiUtils.getScrollViewTopPadding(
                  context: context,
                  appBarHeightPercentage: UiUtils.appBarMediumtHeightPercentage,
                ),
                bottom: MediaQuery.of(context).size.height * 0.06,
              ),
              child: Column(
                children: [
                  QuestionContainer(
                    isMathQuestion:
                        controller.questions[index].questionType == 1,
                    questionColor: UiUtils.getColorScheme(context).secondary,
                    questionNumber: index + 1,
                    question: controller.questions[index],
                    note: controller.questions[index].note,
                  ),
                  (controller.questions[index].correctAnswer!.length > 1)
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  "${UiUtils.getTranslatedLabel(context, noteKey)} ${UiUtils.getTranslatedLabel(context, selectKey)} ${controller.questions[index].correctAnswer!.length} ${UiUtils.getTranslatedLabel(context, examMultipleAnsNoteKey)}",
                                  style: TextStyle(
                                    color: UiUtils.getColorScheme(context)
                                        .onBackground,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                  const SizedBox(height: 25),
                  ...controller.questions[index].answerOptions!
                      .map(
                        (option) => OptionContainer(
                          quizType: controller.questions[index].questionType!,
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * (0.85),
                            maxHeight: MediaQuery.of(context).size.height *
                                UiUtils.questionContainerHeightPercentage,
                          ),
                          answerOption: option,
                          submittedAnswerId: controller
                              .questions[index].submittedAnswerId!
                              .toString(),
                          submitAnswer: submitAnswer,
                          totalAnswers:
                              controller.questions[index].correctAnswer!.length,
                        ),
                      )
                      .toList(),
                ],
              ),
            );
          },
        );
      }
      return const SizedBox.shrink(); // If no questions available
    });
  }

  Widget buildExamCompleteDialog() {
    return Container(
      alignment: Alignment.center,
      color: UiUtils.getColorScheme(context).secondary.withOpacity(0.5),
      child: AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              "assets/animations/payment_successful.json",
              animate: true,
              errorBuilder: (_, __, ___) => Icon(
                Icons.check_circle,
                size: 100,
                color: UiUtils.getColorScheme(context).onPrimary,
              ),
            ),
            Text(
              UiUtils.getTranslatedLabel(context, examCompletedKey),
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: UiUtils.getColorScheme(context).secondary),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          CustomRoundedButton(
            backgroundColor: UiUtils.getColorScheme(context).primary,
            buttonTitle: UiUtils.getTranslatedLabel(context, homeKey),
            titleColor: Theme.of(context).scaffoldBackgroundColor,
            showBorder: false,
            widthPercentage: 0.3,
            height: 45,
            onTap: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              HomeScreen.homeScreenKey.currentState?.changeBottomNavItem(0);
            },
          ),
          CustomRoundedButton(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            buttonTitle: UiUtils.getTranslatedLabel(context, resultKey),
            titleColor: UiUtils.getColorScheme(context).primary,
            showBorder: true,
            borderColor: UiUtils.getColorScheme(context).primary,
            widthPercentage: 0.3,
            height: 45,
            onTap: () {
              Navigator.pushReplacementNamed(
                context,
                Routes.resultOnline,
                arguments: {
                  "examId": widget.exam.id,
                  "examName": widget.exam.title,
                  "subjectName": widget.exam.subject.showType
                      ? widget.exam.subject.subjectNameWithType
                      : widget.exam.subject.name,
                },
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => onBackPress(),
      child: Scaffold(
        floatingActionButton: isExamCompleted || isSubmissionInProgress
            ? null
            : buildBottomButton(),
        //bottom center button
        floatingActionButtonLocation:
            FloatingActionButtonLocation.miniCenterDocked,
        body: Stack(
          children: [
            buildPageView(),
            buildOnlineExamAppbar(context),
            if (isSubmissionInProgress)
              Container(
                alignment: Alignment.center,
                color:
                    UiUtils.getColorScheme(context).secondary.withOpacity(0.5),
                child: const CircularProgressIndicator(),
              ),
            if (isExamCompleted) buildExamCompleteDialog(),
            // BlocConsumer<ExamOnlineController, Examonlines>(
            //   listener: (context, state) {
            //     if (state is ExamOnlineAnswerSubmissionFail) {
            //       isSubmissionInProgress = false;
            //       UiUtils.showCustomSnackBar(
            //         context: context,
            //         errorMessage: UiUtils.getErrorMessageFromErrorCode(
            //           context,
            //           state.responseMessage,
            //         ),
            //         backgroundColor: UiUtils.getColorScheme(context).error,
            //       );
            //       Navigator.of(context).pop();
            //     }
            //     if (state is ExamOnlineAnswerSubmitted) {
            //       isExamQuestionStatusBottomsheetOpen = true;
            //       isSubmissionInProgress = false;
            //     }
            //     if (state is ExamOnlineFetchInProgress) {
            //       isSubmissionInProgress = true;
            //     }
            //   },
            //   builder: (context, state) {
            //     if (state is ExamOnlineAnswerSubmitted) {
            //       return buildExamCompleteDialog();
            //     }
            //     if (isSubmissionInProgress) {
            //       return const Center(child: CircularProgressIndicator());
            //     }
            //     return const SizedBox.shrink();
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}

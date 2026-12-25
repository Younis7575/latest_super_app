import 'package:fuodz/E-School/Controller/downloadFileCubit.dart';
import 'package:fuodz/E-School/data/repositories/subjectRepository.dart';
import 'package:fuodz/E-School/data/repositories/classRepository.dart';
import 'package:fuodz/E-School/Controller/changePasswordCubit.dart';
import 'package:fuodz/E-School/Controller/appSettingsCubit.dart';
import 'package:fuodz/E-School/Controller/examTimeTableCubit.dart';
import 'package:fuodz/E-School/Controller/examDetailsCubit.dart';
import 'package:fuodz/E-School/Controller/topicStudyMaterialCubit.dart';
import 'package:fuodz/E-School/Controller/subjectAnnouncementsCubit.dart';
import 'package:fuodz/E-School/Controller/subjectLessonsCubit.dart';
import 'package:fuodz/E-School/Controller/selectElectiveSubjectsCubit.dart';
import 'package:fuodz/E-School/Controller/classElectiveSubjectsCubit.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fuodz/E-School/app/appLocalization.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/Controller/appConfigurationCubit.dart';
import 'package:fuodz/E-School/Controller/assignmentsCubit.dart';
import 'package:fuodz/E-School/Controller/attendanceCubit.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/examsOnlineCubit.dart';
import 'package:fuodz/E-School/Controller/examTabSelectionCubit.dart';
import 'package:fuodz/E-School/Controller/holidaysCubit.dart';
import 'package:fuodz/E-School/Controller/noticeBoardCubit.dart';
import 'package:fuodz/E-School/Controller/notificationSettingsCubit.dart';
import 'package:fuodz/E-School/Controller/reportTabSelectionCubit.dart';
import 'package:fuodz/E-School/Controller/resultOnlineCubit.dart';
import 'package:fuodz/E-School/Controller/resultsCubit.dart';
import 'package:fuodz/E-School/Controller/resultsOnlineCubit.dart';
import 'package:fuodz/E-School/Controller/resultTabSelectionCubit.dart';
import 'package:fuodz/E-School/Controller/studentParentDetailsCubit.dart';
import 'package:fuodz/E-School/Controller/studentSubjectAndSlidersCubit.dart';
import 'package:fuodz/E-School/Controller/timeTableCubit.dart';
import 'package:fuodz/E-School/Controller/undoAssignmentSubmissionCubit.dart';
import 'package:fuodz/E-School/Controller/uploadAssignmentCubit.dart';
import 'package:fuodz/E-School/data/models/student.dart';
import 'package:fuodz/E-School/data/repositories/announcementRepository.dart';
import 'package:fuodz/E-School/data/repositories/assignmentRepository.dart';
import 'package:fuodz/E-School/data/repositories/authRepository.dart';
import 'package:fuodz/E-School/data/repositories/examRepository.dart';
import 'package:fuodz/E-School/data/repositories/resultRepository.dart';
import 'package:fuodz/E-School/data/repositories/settingsRepository.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/cubits/examOnlineCubit.dart';
import 'package:fuodz/E-School/ui/screens/home/cubits/assignmentsTabSelectionCubit.dart';
import 'package:fuodz/E-School/ui/screens/reports/cubits/assignmentReportCubit.dart';
import 'package:fuodz/E-School/ui/screens/reports/cubits/onlineExamReportCubit.dart';
import 'package:fuodz/E-School/ui/screens/reports/repositories/reportRepository.dart';
import 'package:fuodz/E-School/ui/styles/colors.dart';
import 'package:fuodz/E-School/ui/widgets/customRoundedButton.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/utils/api.dart';
import 'package:fuodz/E-School/utils/hiveBoxKeys.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:fuodz/constants/app_routes.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// E-School inside the super app: same set-up as `initializeApp()` / `MyApp` in
/// app.dart, but as a page with its own Navigator instead of a second app.
class SchoolApp extends StatefulWidget {
  const SchoolApp({Key? key}) : super(key: key);

  /// Has to finish before [SchoolApp] is opened.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(showCaseBoxKey);
    await Hive.openBox(authBoxKey);
    await Hive.openBox(settingsBoxKey);
    await Hive.openBox(studentSubjectsBoxKey);

    // Fresh ones each time: somebody else may have signed in meanwhile.
    _put(AuthController(AuthRepository()));
    _put(NotificationSettingsController(SettingsRepository()));
    _put(StudentRepository());
    _put(AppConfigurationController(SystemRepository()));
    _put(NoticeBoardController(AnnouncementRepository()));
    _put(StudentSubjectsAndSlidersController(
      studentRepository: Get.find(),
      systemRepository: SystemRepository(),
    ));
    _put(ExamTabSelectionController());
    _put(ExamsOnlineController(ExamOnlineRepository()));
    _put(ExamOnlineController(ExamOnlineRepository()));
    _put(ResultTabSelectionController());
    _put(ResultOnlineController(ResultOnlineRepository()));
    _put(ResultsOnlineController(ResultOnlineRepository()));
    _put(ReportTabSelectionController());
    _put(AssignmentReportController(ReportRepository()));
    _put(OnlineExamReportController(ReportRepository()));
    _put(UploadAssignmentController(AssignmentRepository()));
    _put(UndoAssignmentSubmissionController(AssignmentRepository()));
    _put(TimeTableController(StudentRepository()));
    _put(StudentParentDetailsController(StudentRepository()));
    _put(AssignmentsController(AssignmentRepository()));
    _put(AttendanceController(StudentRepository()));
    _put(HolidaysController(SystemRepository()));
    _put(AssignmentsTabSelectionController());
    _put(ResultsController(StudentRepository()));
    _put(ClassElectiveSubjectsController(ClassRepository()));
    _put(SelectElectiveSubjectsController(StudentRepository()));
    _put(SubjectLessonsController(SubjectRepository()));
    _put(SubjectAnnouncementController(AnnouncementRepository()));
    _put(TopicStudyMaterialController(SubjectRepository()));
    _put(ExamDetailsController(StudentRepository()));
    _put(ExamTimeTableController(StudentRepository()));
    _put(DownloadFileController(SubjectRepository()));
    _put(AppSettingsController(SystemRepository()));
    _put(ChangePasswordController(AuthRepository()));
  }

  static void _put<T>(T controller) {
    if (Get.isRegistered<T>()) {
      Get.delete<T>(force: true);
    }
    Get.put<T>(controller);
  }

  @override
  State<SchoolApp> createState() => _SchoolAppState();
}

class _SchoolAppState extends State<SchoolApp> {
  late final _RouteDepthObserver _depth = _RouteDepthObserver(() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  });

  bool _loading = true;
  bool _signedIn = false;

  /// Why the school cannot be opened, in words or as an error code.
  String? _error;

  @override
  void initState() {
    super.initState();
    _open();
  }

  /// The super app's own sign-in tells our server which student this is.
  Future<void> _open() async {
    setState(() {
      _loading = true;
      _error = null;
      _signedIn = AuthServices.authenticated();
    });
    if (_signedIn) {
      try {
        final result =
            await Api.get(url: Api.studentProfile, useAuthToken: true);
        await Get.find<AppConfigurationController>().fetchAppConfiguration();
        Get.find<AuthController>()
            .openAs(Student.fromJson(Map.from(result['data'])));
      } on SignedOutException {
        _signedIn = false;
      } catch (e) {
        _error = e.toString();
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _signIn() async {
    await Navigator.of(context).pushNamed(AppRoutes.loginRoute);
    if (mounted) _open();
  }

  Widget _buildMessage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(
          color: Colors.white,
          onPressed: () => Navigator.of(this.context).pop(),
        ),
      ),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator(color: primaryColor)
            : SingleChildScrollView(
                child: _signedIn
                    ? ErrorContainer(
                        errorMessageCode: _error ?? "",
                        errorMessage: _error,
                        onTapRetry: _open,
                      )
                    : Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.school,
                              size: 110,
                              color: primaryColor,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              "Please sign in to open your school",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            CustomRoundedButton(
                              height: 45,
                              widthPercentage: 0.5,
                              backgroundColor: primaryColor,
                              titleColor: Colors.white,
                              buttonTitle: UiUtils.getTranslatedLabel(
                                  context, signInKey),
                              showBorder: false,
                              onTap: _signIn,
                            ),
                          ],
                        ),
                      ),
              ),
      ),
    );
  }

  Future<void> _onBack() async {
    final handled =
        await UiUtils.rootNavigatorKey.currentState?.maybePop() ?? false;
    if (!handled && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // The school's pages are light. The super app's theme writes in white, so
    // the school starts from a light theme of its own, as it did when it was a
    // separate app.
    final theme = ThemeData(
      brightness: Brightness.light,
      useMaterial3: Theme.of(context).useMaterial3,
    );
    final ready = !_loading && _signedIn && _error == null;
    return PopScope(
      // iOS: keep the swipe-back gesture on the first school page.
      canPop: !ready || (Platform.isIOS && _depth.value <= 1),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Theme(
        data: theme.copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(theme.textTheme).apply(
            bodyColor: secondaryColor,
            displayColor: secondaryColor,
          ),
          iconTheme: const IconThemeData(color: secondaryColor),
          scaffoldBackgroundColor: pageBackgroundColor,
          colorScheme: theme.colorScheme.copyWith(
            primary: primaryColor,
            onPrimary: onPrimaryColor,
            secondary: secondaryColor,
            background: backgroundColor,
            error: errorColor,
            onSecondary: onSecondaryColor,
            onBackground: onBackgroundColor,
          ),
        ),
        child: Localizations.override(
          context: context,
          locale: UiUtils.getLocaleFromLanguageCode(
            SettingsRepository().getCurrentLanguageCode(),
          ),
          delegates: const [AppLocalization.delegate],
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: secondaryColor),
            child: ready
                ? Navigator(
                    key: UiUtils.rootNavigatorKey,
                    observers: [_depth],
                    initialRoute: Routes.home,
                    onGenerateRoute: Routes.onGenerateRouted,
                  )
                : Builder(builder: _buildMessage),
          ),
        ),
      ),
    );
  }
}

class _RouteDepthObserver extends NavigatorObserver {
  _RouteDepthObserver(this.onChanged);

  final VoidCallback onChanged;
  int value = 0;

  @override
  void didPush(Route route, Route? previousRoute) {
    value++;
    onChanged();
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    value--;
    onChanged();
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    value--;
    onChanged();
  }
}

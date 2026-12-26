import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/electiveSubject.dart';
import 'package:fuodz/E-School/data/models/sliderDetails.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';
import 'package:get/get.dart';

class StudentSubjectsAndSlidersState {
  const StudentSubjectsAndSlidersState();
}

class StudentSubjectsAndSlidersInitial extends StudentSubjectsAndSlidersState {}

class StudentSubjectsAndSlidersFetchInProgress extends StudentSubjectsAndSlidersState {}

class StudentSubjectsAndSlidersFetchSuccess extends StudentSubjectsAndSlidersState {
  final List<Subject> electiveSubjects;
  final List<Subject> coreSubjects;
  final List<SliderDetails> sliders;
  final bool doesClassHaveElectiveSubjects;

  StudentSubjectsAndSlidersFetchSuccess({
    required this.coreSubjects,
    required this.doesClassHaveElectiveSubjects,
    required this.electiveSubjects,
    required this.sliders,
  });
}

class StudentSubjectsAndSlidersFetchFailure extends StudentSubjectsAndSlidersState {
  final String errorMessage;

  StudentSubjectsAndSlidersFetchFailure(this.errorMessage);
}

class StudentSubjectsAndSlidersController extends GetxController {
  final StudentRepository studentRepository;
  final SystemRepository systemRepository;

  final state = Rx<StudentSubjectsAndSlidersState>(StudentSubjectsAndSlidersInitial());

  StudentSubjectsAndSlidersController({
    required this.studentRepository,
    required this.systemRepository,
  });

  Future<void> fetchSubjectsAndSliders() async {
    state.value = StudentSubjectsAndSlidersFetchInProgress();
    try {
      final subjects = await studentRepository.fetchSubjects();
      final sliders = await systemRepository.fetchSliders();

      state.value = StudentSubjectsAndSlidersFetchSuccess(
        doesClassHaveElectiveSubjects: subjects['doesClassHaveElectiveSubjects'],
        coreSubjects: Safe.listOf<Subject>(subjects['coreSubjects']),
        electiveSubjects: Safe.listOf<Subject>(subjects['electiveSubjects']),
        sliders: sliders,
      );
    } catch (e) {
      state.value = StudentSubjectsAndSlidersFetchFailure(e.toString());
    }
  }

  void updateElectiveSubjects(List<ElectiveSubject> electiveSubjects) {
    if (state.value is StudentSubjectsAndSlidersFetchSuccess) {
      studentRepository.setLocalElectiveSubjects(electiveSubjects);
      state.value = StudentSubjectsAndSlidersFetchSuccess(
        doesClassHaveElectiveSubjects:
            (state.value as StudentSubjectsAndSlidersFetchSuccess).doesClassHaveElectiveSubjects,
        sliders: (state.value as StudentSubjectsAndSlidersFetchSuccess).sliders,
        coreSubjects: (state.value as StudentSubjectsAndSlidersFetchSuccess).coreSubjects,
        electiveSubjects: electiveSubjects,
      );
    }
  }

  List<Subject> getSubjects() {
    if (state.value is StudentSubjectsAndSlidersFetchSuccess) {
      List<Subject> subjects = [];
      subjects.addAll(
        (state.value as StudentSubjectsAndSlidersFetchSuccess)
            .coreSubjects
            .where((element) => element.id != 0)
            .toList(),
      );

      subjects.addAll(
        (state.value as StudentSubjectsAndSlidersFetchSuccess)
            .electiveSubjects
            .where((element) => element.id != 0)
            .toList(),
      );

      return subjects;
    }

    return [];
  }

  List<Subject> getSubjectsForAssignmentContainer() {
    return getSubjects()
      ..insert(
        0,
        Subject(
          bgColor: "",
          id: 0,
          code: "",
          image: "",
          mediumId: 1,
          name: "",
          type: "",
        ),
      );
  }

  List<Subject> getElectiveSubjects() {
    if (state.value is StudentSubjectsAndSlidersFetchSuccess) {
      return (state.value as StudentSubjectsAndSlidersFetchSuccess)
          .electiveSubjects
          .where((element) => element.id != 0)
          .toList();
    }
    return [];
  }

  List<SliderDetails> getSliders() {
    if (state.value is StudentSubjectsAndSlidersFetchSuccess) {
      return (state.value as StudentSubjectsAndSlidersFetchSuccess).sliders;
    }
    return [];
  }

  void clearSubjects() {
    studentRepository.setLocalCoreSubjects([]);
    studentRepository.setLocalElectiveSubjects([]);
    state.value = StudentSubjectsAndSlidersInitial();
  }
}

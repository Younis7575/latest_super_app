import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/studyMaterial.dart';
import 'package:fuodz/E-School/data/repositories/subjectRepository.dart';
import 'package:get/get.dart';

abstract class TopicStudyMaterialState extends Equatable {}

class TopicStudyMaterialInitial extends TopicStudyMaterialState {
  @override
  List<Object?> get props => [];
}

class TopicStudyMaterialFetchInProgress extends TopicStudyMaterialState {
  @override
  List<Object?> get props => [];
}

class TopicStudyMaterialFetchSuccess extends TopicStudyMaterialState {
  final List<StudyMaterial> studyMaterials;

  TopicStudyMaterialFetchSuccess({required this.studyMaterials});
  
  @override
  List<Object?> get props => [studyMaterials];
}

class TopicStudyMaterialFetchFailure extends TopicStudyMaterialState {
  final String errorMessage;

  TopicStudyMaterialFetchFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class TopicStudyMaterialController extends GetxController {
  final SubjectRepository _subjectRepository;

  // Using an observable for state management
  final state = Rx<TopicStudyMaterialState>(TopicStudyMaterialInitial());

  TopicStudyMaterialController(this._subjectRepository);

  void fetchStudyMaterials({
    required int lessonId,
    required int topicId,
    required bool userParentApi,
    int? childId,
  }) {
    state.value = TopicStudyMaterialFetchInProgress();
    _subjectRepository
        .getStudyMaterialOfTopic(
          childId: childId ?? 0,
          useParentApi: userParentApi,
          lessonId: lessonId,
          topicId: topicId,
        )
        .then((value) {
          state.value = TopicStudyMaterialFetchSuccess(studyMaterials: value);
        })
        .catchError((e) {
          state.value = TopicStudyMaterialFetchFailure(e.toString());
        });
  }
}

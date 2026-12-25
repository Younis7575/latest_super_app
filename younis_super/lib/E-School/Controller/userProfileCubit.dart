import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/parent.dart';
import 'package:fuodz/E-School/data/models/student.dart';
import 'package:fuodz/E-School/data/repositories/authRepository.dart';
import 'package:get/get.dart';

abstract class UserProfileState extends Equatable {}

class UserProfileInitial extends UserProfileState {
  @override
  List<Object?> get props => [];
}

class UserProfileFetchInProgress extends UserProfileState {
  @override
  List<Object?> get props => [];
}

class UserProfileFetchSuccess extends UserProfileState {
  final bool wasUserLoggedIn;

  UserProfileFetchSuccess({required this.wasUserLoggedIn});
  @override
  List<Object?> get props => [wasUserLoggedIn];
}

class UserProfileFetchFailure extends UserProfileState {
  final String errorMessage;

  UserProfileFetchFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class UserProfileController extends GetxController {
  final AuthRepository _authRepository;

  UserProfileController(this._authRepository);

  // Using an observable for state management
  final state = Rx<UserProfileState>(UserProfileInitial());

  bool get isFetched => true;

  Future<void> fetchAndSetUserProfile() async {
    state.value = UserProfileFetchInProgress();
    if (_authRepository.getIsLogIn()) {
      try {
        if (_authRepository.getIsStudentLogIn()) {
          final Student? student = await _authRepository.fetchStudentProfile();
          if (student == null) {
            _authRepository.signOutUser();
          } else {
            _authRepository.setStudentDetails(student);
          }
        } else {
          final Parent? parent = await _authRepository.fetchParentProfile();
          if (parent == null) {
            _authRepository.signOutUser();
          } else {
            _authRepository.setParentDetails(parent);
          }
        }
        state.value = UserProfileFetchSuccess(wasUserLoggedIn: true);
      } catch (e) {
        state.value = UserProfileFetchFailure(e.toString());
      }
    } else {
      state.value = UserProfileFetchSuccess(wasUserLoggedIn: false);
    }
  }
}

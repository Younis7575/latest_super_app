import 'package:get/get.dart';
import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/parent.dart';
import 'package:fuodz/E-School/data/models/student.dart';
import 'package:fuodz/E-School/data/repositories/authRepository.dart';

class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class Unauthenticated extends AuthState {}

class Authenticated extends AuthState {
  final String jwtToken;
  final bool isStudent;
  final Student student;
  final Parent parent;

  Authenticated({
    required this.jwtToken,
    required this.isStudent,
    required this.student,
    required this.parent,
  });

  @override
  List<Object?> get props => [jwtToken, parent, student, isStudent];
}

class AuthController extends GetxController {
  final AuthRepository authRepository;

  final authState = Rx<AuthState>(AuthInitial());

  AuthController(this.authRepository) {
    _checkIsAuthenticated();
  }

  get state => null;

  void _checkIsAuthenticated() {
    if (authRepository.getIsLogIn()) {
      authState.value = Authenticated(
        jwtToken: authRepository.getJwtToken(),
        isStudent: authRepository.getIsStudentLogIn(),
        parent: authRepository.getIsStudentLogIn()
            ? Parent.fromJson({})
            : authRepository.getParentDetails(),
        student: authRepository.getIsStudentLogIn()
            ? authRepository.getStudentDetails()
            : Student.fromJson({}),
      );
    } else {
      authState.value = Unauthenticated();
    }
  }

  void authenticateUser({
    required String jwtToken,
    required bool isStudent,
    required Parent parent,
    required Student student,
  }) {
    authRepository.setJwtToken(jwtToken);
    authRepository.setIsLogIn(true);
    authRepository.setIsStudentLogIn(isStudent);
    authRepository.setStudentDetails(student);
    authRepository.setParentDetails(parent);

    // Update authState
    authState.value = Authenticated(
      jwtToken: jwtToken,
      isStudent: isStudent,
      student: student,
      parent: parent,
    );
  }

  /// The super app has signed the student in; nothing is stored here.
  void openAs(Student student) {
    authState.value = Authenticated(
      jwtToken: "",
      isStudent: true,
      student: student,
      parent: Parent.fromJson({}),
    );
  }

  Student getStudentDetails() {
    if (authState.value is Authenticated) {
      return (authState.value as Authenticated).student;
    }
    return Student.fromJson({});
  }

  Parent getParentDetails() {
    if (authState.value is Authenticated) {
      return (authState.value as Authenticated).parent;
    }
    return Parent.fromJson({});
  }

  bool isParent() {
    if (authState.value is Authenticated) {
      return !(authState.value as Authenticated).isStudent;
    }
    return false;
  }

  void signOut() {
    authRepository.signOutUser();
    authState.value = Unauthenticated();
  }
}

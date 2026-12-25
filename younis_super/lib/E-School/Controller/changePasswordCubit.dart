import 'package:fuodz/E-School/data/repositories/authRepository.dart';
import 'package:get/get.dart';

class ChangePasswordController extends GetxController {
  final AuthRepository _authRepository;

  final isLoading = false.obs;

  ChangePasswordController(this._authRepository);

  /// Gives the reason when the password was not changed.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newConfirmedPassword,
  }) async {
    isLoading.value = true;
    try {
      await _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newConfirmedPassword: newConfirmedPassword,
      );
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}

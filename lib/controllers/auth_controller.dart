import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';

class AuthController extends GetxController {
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxString userName = 'Demo Student'.obs;

  Future<void> login(String email, String password) async {
    errorMessage.value = '';
    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'Email and password are required';
      return;
    }

    isLoading.value = true;
    try {
      final result = await ApiService.login(
        email: email,
        password: password,
      );
      if (result['success'] == true && result['data'] != null) {
        final token = result['data']['token'] ?? '';
        ApiService.saveToken(token);
        userName.value = result['data']['user']?['name'] ?? 'Demo Student';
        Get.offAllNamed(AppRoutes.home);
      } else {
        errorMessage.value = result['message'] ?? 'Login failed';
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup(String name, String email, String password) async {
    errorMessage.value = '';
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      errorMessage.value = 'All fields are required';
      return;
    }

    isLoading.value = true;
    try {
      final result = await ApiService.register(
        name: name,
        email: email,
        password: password,
      );
      if (result['success'] == true && result['data'] != null) {
        final token = result['data']['token'] ?? '';
        ApiService.saveToken(token);
        userName.value = result['data']['user']?['name'] ?? name;
        Get.offAllNamed(AppRoutes.home);
      } else {
        errorMessage.value = result['message'] ?? 'Signup failed';
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

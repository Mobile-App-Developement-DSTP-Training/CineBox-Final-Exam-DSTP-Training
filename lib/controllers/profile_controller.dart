import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class ProfileController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxString name = 'Demo Student'.obs;
  RxString email = 'demo@cinebox.com'.obs;
  RxInt watchlistCount = 0.obs;
  RxInt reviewCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    name.value = authController.userName.value;
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    if (ApiService.token.isEmpty) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await ApiService.getProfile();
      if (result['success'] == true && result['data'] != null) {
        final user = result['data']['user'] ?? result['data'];
        name.value = user['name'] ?? name.value;
        email.value = user['email'] ?? email.value;
        watchlistCount.value = user['watchlistCount'] ?? 0;
        reviewCount.value = user['reviewCount'] ?? 0;
        authController.userName.value = name.value;
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateName(String newName) async {
    if (newName.trim().isEmpty) {
      Get.snackbar('Error', 'Name cannot be empty');
      return;
    }
    isLoading.value = true;
    try {
      final result = await ApiService.updateProfile(newName.trim());
      if (result['success'] == true) {
        name.value = newName.trim();
        authController.userName.value = name.value;
        Get.snackbar('CineBox', result['message'] ?? 'Profile updated!');
      } else {
        Get.snackbar('Error', result['message'] ?? 'Update failed');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    ApiService.clearToken();
    Get.offAllNamed(AppRoutes.login);
  }
}

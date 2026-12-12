import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_colors.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    if (ApiService.token.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    try {
      final result = await ApiService.getMe();
      if (result['success'] == true && result['data'] != null) {
        final user = result['data']['user'] ?? result['data'];
        final authController = Get.find<AuthController>();
        authController.userName.value = user['name'] ?? 'Demo Student';
        Get.offAllNamed(AppRoutes.home);
      } else {
        ApiService.clearToken();
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (_) {
      ApiService.clearToken();
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.yellow,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.local_movies_rounded,
                color: AppColors.black,
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'CineBox',
              style: TextStyle(
                color: AppColors.offWhite,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: AppColors.yellow),
          ],
        ),
      ),
    );
  }
}

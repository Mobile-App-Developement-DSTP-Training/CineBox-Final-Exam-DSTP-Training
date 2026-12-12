import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final AuthController controller = Get.find<AuthController>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBg,
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x38F5B83D),
                    Color(0x000F1117),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderDark),
                  ),
                  child: SvgPicture.asset(
                    AppAssets.backIcon,
                    colorFilter: const ColorFilter.mode(
                      AppColors.offWhite,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Create account', style: TextStyle(color: AppColors.offWhite, fontSize: 28, fontWeight: FontWeight.w700,)),
              const SizedBox(height: 6),
              const Text('Join CineBox to build your watchlist and share reviews.', style: TextStyle(color: AppColors.lightGrey, fontSize: 15,
                ),
              ),
              const SizedBox(height: 28),
              CustomTextField(
                controller: nameController,
                label: 'Full name',
                hintText: 'Ali Khan',
                prefixIconAsset: AppAssets.userIcon,
              ),
              const SizedBox(height: 18),
              CustomTextField(
                controller: emailController,
                label: 'Email',
                hintText: 'ali@test.com',
                prefixIconAsset: AppAssets.mailIcon,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 18),
              CustomTextField(
                controller: passwordController,
                label: 'Password',
                hintText: '••••••••',
                prefixIconAsset: AppAssets.passwordIcon,
                isPassword: true,
              ),
              const SizedBox(height: 18),
              CustomTextField(
                controller: confirmPasswordController,
                label: 'Confirm password',
                hintText: '••••••••',
                prefixIconAsset: AppAssets.passwordIcon,
                isPassword: true,
              ),
              const SizedBox(height: 12),
              Obx(
                () => controller.errorMessage.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          controller.errorMessage.value,
                          style: const TextStyle(
                            color: AppColors.red,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : const SizedBox(),
              ),
              const SizedBox(height: 16),
              Obx(
                () => CustomButton(text: 'Create account',
                  isLoading: controller.isLoading.value,
                  onPressed: () {
                    if (passwordController.text !=
                        confirmPasswordController.text) {
                      Get.snackbar('Error', 'Passwords do not match');
                      return;
                    }
                    controller.signup(
                      nameController.text.trim(),
                      emailController.text.trim(),
                      passwordController.text,
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(
                      color: AppColors.lightGrey,
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Text(
                      'Log in',
                      style: TextStyle(
                        color: AppColors.yellow,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
        ],
      ),
    );
  }
}

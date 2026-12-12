import 'package:get/get.dart';
import '../views/bottom_nav_view.dart';
import '../views/login_view.dart';
import '../views/movie_detail_view.dart';
import '../views/signup_view.dart';
import '../views/splash_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final List<GetPage> pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(name: AppRoutes.signup, page: () => const SignupView()),
    GetPage(name: AppRoutes.home, page: () => BottomNavView()),
    GetPage(
      name: AppRoutes.movieDetail,
      page: () => MovieDetailView(movieId: Get.arguments as int),
    ),
  ];
}

import 'package:get/get.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';
import 'profile_controller.dart';

class WatchlistController extends GetxController {
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxList<MovieModel> movies = <MovieModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchWatchlist();
  }

  Future<void> fetchWatchlist() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await ApiService.getWatchlist();
      final List<dynamic> raw = res['data'] is List
          ? res['data']
          : (res['data']?['movies'] as List<dynamic>? ?? []);
      movies.assignAll(raw.map((e) => MovieModel.fromJson(e)));
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeMovie(int movieId) async {
    try {
      await ApiService.removeFromWatchlist(movieId);
      movies.removeWhere((m) => m.id == movieId);
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().fetchProfile();
      }
      Get.snackbar('Watchlist', 'Removed from watchlist');
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''));
    }
  }
}

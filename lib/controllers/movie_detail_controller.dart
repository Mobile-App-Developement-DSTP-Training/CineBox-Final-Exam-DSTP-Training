import 'package:get/get.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import '../services/api_service.dart';
import 'profile_controller.dart';
import 'watchlist_controller.dart';

class MovieDetailController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isSubmittingReview = false.obs;
  RxString errorMessage = ''.obs;

  Rx<MovieModel?> movie = Rx<MovieModel?>(null);
  RxList<ReviewModel> reviews = <ReviewModel>[].obs;
  RxBool isInWatchlist = false.obs;

  Future<void> fetchMovieDetail(int movieId) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final detailRes = await ApiService.getMovieDetail(movieId);
      final reviewRes = await ApiService.getMovieReviews(movieId);

      final m = MovieModel.fromJson(detailRes['data'] ?? {});
      movie.value = m;
      isInWatchlist.value = m.isInWatchlist;

      final List<dynamic> rawReviews = reviewRes['data'] is List
          ? reviewRes['data']
          : (reviewRes['data']?['reviews'] as List<dynamic>? ?? []);
      reviews.assignAll(rawReviews.map((e) => ReviewModel.fromJson(e)));
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleWatchlist() async {
    final m = movie.value;
    if (m == null) return;

    try {
      if (isInWatchlist.value) {
        await ApiService.removeFromWatchlist(m.id);
        isInWatchlist.value = false;
        Get.snackbar('Watchlist', 'Removed from watchlist');
      } else {
        await ApiService.addToWatchlist(m.id);
        isInWatchlist.value = true;
        Get.snackbar('Watchlist', 'Added to watchlist');
      }
      if (Get.isRegistered<WatchlistController>()) {
        Get.find<WatchlistController>().fetchWatchlist();
      }
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().fetchProfile();
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> submitReview(int rating, String comment) async {
    final m = movie.value;
    if (m == null) return;
    if (comment.trim().length < 3) {
      Get.snackbar('Error', 'Comment must be at least 3 characters');
      return;
    }

    isSubmittingReview.value = true;
    try {
      await ApiService.addReview(
        movieId: m.id,
        rating: rating,
        comment: comment.trim(),
      );
      Get.back();
      Get.snackbar('Review', 'Review added!');
      await fetchMovieDetail(m.id);
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().fetchProfile();
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isSubmittingReview.value = false;
    }
  }
}

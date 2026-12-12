import 'package:get/get.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';

class MovieSearchController extends GetxController {
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxString query = ''.obs;
  RxList<MovieModel> results = <MovieModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    debounce(
      query,
      (_) => searchMovies(),
      time: const Duration(milliseconds: 500),
    );
  }

  Future<void> searchMovies() async {
    final q = query.value.trim();
    if (q.isEmpty) {
      results.clear();
      errorMessage.value = '';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await ApiService.searchMovies(q: q);
      final data = res['data'];
      final List<dynamic> raw = data is List
          ? data
          : (data?['results'] ?? data?['movies'] ?? []);
      results.assignAll(raw.map((e) => MovieModel.fromJson(e)));
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

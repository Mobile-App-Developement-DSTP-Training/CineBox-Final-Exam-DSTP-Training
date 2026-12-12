import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';

class HomeController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isMoreLoading = false.obs;
  RxString errorMessage = ''.obs;

  RxList<GenreModel> genres = <GenreModel>[].obs;
  RxList<MovieModel> trendingMovies = <MovieModel>[].obs;
  RxList<MovieModel> popularMovies = <MovieModel>[].obs;

  RxInt selectedGenreIndex = 0.obs;
  int _currentPage = 1;
  bool _hasMore = true;

  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    fetchHomeData();
    scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200 &&
        !isMoreLoading.value &&
        _hasMore) {
      loadMorePopular();
    }
  }

  Future<void> fetchHomeData() async {
    isLoading.value = true;
    errorMessage.value = '';
    _currentPage = 1;
    _hasMore = true;

    try {
      final genreRes = await ApiService.getGenres();
      final trendingRes = await ApiService.getTrending();
      final popularRes = await ApiService.getMovies(page: 1, limit: 10);

      final genreList = (genreRes['data'] as List<dynamic>? ?? [])
          .map((e) => GenreModel.fromJson(e))
          .toList();
      genres.assignAll([GenreModel(id: 0, name: 'All'), ...genreList]);

      final trendingList = (trendingRes['data'] as List<dynamic>? ?? [])
          .map((e) => MovieModel.fromJson(e))
          .toList();
      trendingMovies.assignAll(trendingList);

      final popularData = popularRes['data'];
      final List<dynamic> popularRaw = popularData is List
          ? popularData
          : (popularData?['results'] ?? popularData?['movies'] ?? []);
      popularMovies.assignAll(popularRaw.map((e) => MovieModel.fromJson(e)));
      if (popularRaw.length < 10) _hasMore = false;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectGenre(int index) async {
    selectedGenreIndex.value = index;
    _currentPage = 1;
    _hasMore = true;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final int? genreId =
          genres[index].id == 0 ? null : genres[index].id;
      final res = await ApiService.getMovies(
        page: 1,
        limit: 10,
        genreId: genreId,
      );
      final data = res['data'];
      final List<dynamic> raw = data is List
          ? data
          : (data?['results'] ?? data?['movies'] ?? []);
      popularMovies.assignAll(raw.map((e) => MovieModel.fromJson(e)));
      if (raw.length < 10) _hasMore = false;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMorePopular() async {
    isMoreLoading.value = true;
    try {
      _currentPage++;
      final int? genreId = genres.isNotEmpty && genres[selectedGenreIndex.value].id != 0
          ? genres[selectedGenreIndex.value].id
          : null;
      final res = await ApiService.getMovies(
        page: _currentPage,
        limit: 10,
        genreId: genreId,
      );
      final data = res['data'];
      final List<dynamic> raw = data is List
          ? data
          : (data?['results'] ?? data?['movies'] ?? []);
      if (raw.isEmpty) {
        _hasMore = false;
      } else {
        popularMovies.addAll(raw.map((e) => MovieModel.fromJson(e)));
        if (raw.length < 10) _hasMore = false;
      }
    } catch (_) {
      _currentPage--;
    } finally {
      isMoreLoading.value = false;
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}

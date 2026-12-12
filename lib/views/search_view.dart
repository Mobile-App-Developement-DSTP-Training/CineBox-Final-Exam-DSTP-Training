import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/movie_search_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';

class SearchView extends StatelessWidget {
  SearchView({super.key});

  final MovieSearchController controller = Get.put(MovieSearchController());
  final TextEditingController textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Find movies by title, actor or director',
                style: TextStyle(
                  color: AppColors.lightGrey,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.yellow),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      AppAssets.searchIcon,
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        AppColors.lightGrey,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: textController,
                        onChanged: (val) => controller.query.value = val,
                        style: const TextStyle(
                          color: AppColors.offWhite,
                          fontSize: 15,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search movies, actors, directors',
                          hintStyle: TextStyle(
                            color: AppColors.lightGrey,
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    Obx(
                      () => controller.query.value.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                textController.clear();
                                controller.query.value = '';
                              },
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.blackBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: AppColors.lightGrey,
                                  size: 16,
                                ),
                              ),
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.yellow),
                    );
                  }

                  if (controller.errorMessage.value.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            controller.errorMessage.value,
                            style: const TextStyle(
                              color: AppColors.red,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: controller.searchMovies,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.yellow,
                            ),
                            child: const Text(
                              'Retry',
                              style: TextStyle(color: AppColors.black),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (controller.query.value.trim().isEmpty) {
                    return const Center(
                      child: Text(
                        'Type to search movies...',
                        style: TextStyle(
                          color: AppColors.lightGrey,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }

                  if (controller.results.isEmpty) {
                    return Center(
                      child: Text(
                        'No results for "${controller.query.value}"',
                        style: const TextStyle(
                          color: AppColors.lightGrey,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${controller.results.length} results for "${controller.query.value}"',
                        style: const TextStyle(
                          color: AppColors.lightGrey,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: GridView.builder(
                          itemCount: controller.results.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.56,
                          ),
                          itemBuilder: (context, index) {
                            final movie = controller.results[index];
                            return GestureDetector(
                              onTap: () => Get.toNamed(
                                AppRoutes.movieDetail,
                                arguments: movie.id,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: movie.posterUrl.isNotEmpty
                                              ? Image.network(
                                                  movie.posterUrl,
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) =>
                                                      Container(
                                                    color: AppColors.cardDark,
                                                  ),
                                                )
                                              : Container(
                                                  color: AppColors.cardDark,
                                                ),
                                        ),
                                        Positioned(
                                          top: 6,
                                          left: 6,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.blackBg,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  color: AppColors.yellow,
                                                  size: 12,
                                                ),
                                                const SizedBox(width: 3),
                                                Text(
                                                  movie.rating
                                                      .toStringAsFixed(1),
                                                  style: const TextStyle(
                                                    color: AppColors.offWhite,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    movie.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.offWhite,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${movie.year} · ${movie.genres.isNotEmpty ? movie.genres.first : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.lightGrey,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

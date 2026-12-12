import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/watchlist_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';

class WatchlistView extends StatelessWidget {
  WatchlistView({super.key});

  final WatchlistController controller = Get.put(WatchlistController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.yellow),
            );
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.red, fontSize: 14),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: controller.fetchWatchlist,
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
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Watchlist',
                          style: TextStyle(
                            color: AppColors.offWhite,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Movies you saved to watch later',
                          style: TextStyle(
                            color: AppColors.lightGrey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x26F5B83D),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            AppAssets.watchlistYellowIcon,
                            width: 16,
                            height: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${controller.movies.length}',
                            style: const TextStyle(
                              color: AppColors.yellow,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (controller.movies.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Your watchlist is empty.',
                        style: TextStyle(
                          color: AppColors.lightGrey,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: controller.movies.length,
                      itemBuilder: (context, index) {
                        final movie = controller.movies[index];
                        return GestureDetector(
                          onTap: () => Get.toNamed(
                            AppRoutes.movieDetail,
                            arguments: movie.id,
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xB22A2E3A),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.borderDark),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: movie.posterUrl.isNotEmpty
                                      ? Image.network(
                                          movie.posterUrl,
                                          width: 72,
                                          height: 100,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            width: 72,
                                            height: 100,
                                            color: AppColors.blackBg,
                                          ),
                                        )
                                      : Container(
                                          width: 72,
                                          height: 100,
                                          color: AppColors.blackBg,
                                        ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        movie.title,
                                        style: const TextStyle(
                                          color: AppColors.offWhite,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        movie.genres.join(' · '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.lightGrey,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0x26F5B83D),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  color: AppColors.yellow,
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  movie.rating
                                                      .toStringAsFixed(1),
                                                  style: const TextStyle(
                                                    color: AppColors.yellow,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          SvgPicture.asset(
                                            AppAssets.clockIcon,
                                            width: 13,
                                            height: 13,
                                            colorFilter: const ColorFilter.mode(
                                              AppColors.lightGrey,
                                              BlendMode.srcIn,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${movie.duration} · ${movie.year}',
                                            style: const TextStyle(
                                              color: AppColors.lightGrey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Added recently',
                                        style: TextStyle(
                                          color: AppColors.lightGrey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () =>
                                      controller.removeMovie(movie.id),
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: AppColors.deleteBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: SvgPicture.asset(
                                      AppAssets.deleteIcon,
                                      colorFilter: const ColorFilter.mode(
                                        AppColors.deleteRed,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

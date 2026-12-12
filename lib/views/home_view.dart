import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final AuthController authController = Get.find<AuthController>();
  final HomeController controller = Get.put(HomeController());
  final RxInt carouselIndex = 0.obs;

  String _getInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'CB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.trendingMovies.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.yellow),
            );
          }

          if (controller.errorMessage.value.isNotEmpty &&
              controller.trendingMovies.isEmpty) {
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
                      onPressed: controller.fetchHomeData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.yellow,
                      ),
                      child: const Text('Retry', style: TextStyle(color: AppColors.black),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            controller: controller.scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.yellow,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _getInitials(authController.userName.value),
                          style: const TextStyle(
                            color: AppColors.yellow,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Good morning,', style: TextStyle(color: AppColors.lightGrey, fontSize: 12,)),
                          const SizedBox(height: 2),
                          Text(
                            authController.userName.value,
                            style: const TextStyle(
                              color: AppColors.offWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderDark),
                      ),
                      child: SvgPicture.asset(
                        AppAssets.notificationIcon,
                        colorFilter: const ColorFilter.mode(
                          AppColors.offWhite,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (controller.trendingMovies.isNotEmpty) ...[
                  SizedBox(
                    height: 175,
                    child: PageView.builder(
                      itemCount: controller.trendingMovies.length > 3
                          ? 3
                          : controller.trendingMovies.length,
                      onPageChanged: (index) => carouselIndex.value = index,
                      itemBuilder: (context, index) {
                        final movie = controller.trendingMovies[index];
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (movie.backdropUrl.isNotEmpty)
                                Image.network(
                                  movie.backdropUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    color: AppColors.cardDark,
                                  ),
                                )
                              else
                                Container(color: AppColors.cardDark),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xD914161F),
                                      Color(0x668C5214),
                                    ],
                                    begin: Alignment.bottomLeft,
                                    end: Alignment.topRight,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.borderDark,
                                  ),
                                ),
                                child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.yellow,
                                            AppColors.orange,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '#${index + 1} TRENDING',
                                        style: const TextStyle(
                                          color: AppColors.black,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      movie.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.offWhite,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          color: AppColors.yellow,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${movie.rating.toStringAsFixed(1)} · ${movie.genres.isNotEmpty ? movie.genres.first : ''} · ${movie.year}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.lightGrey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    GestureDetector(
                                      onTap: () => Get.toNamed(
                                        AppRoutes.movieDetail,
                                        arguments: movie.id,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.blackBg,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColors.borderDark,
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'View details',
                                              style: TextStyle(
                                                color: AppColors.offWhite,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(width: 4),
                                            Icon(
                                              Icons.chevron_right,
                                              color: AppColors.offWhite,
                                              size: 16,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Transform.rotate(
                                angle: 0.08,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: movie.posterUrl.isNotEmpty
                                      ? Image.network(
                                          movie.posterUrl,
                                          width: 90,
                                          height: 130,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            width: 90,
                                            height: 130,
                                            color: AppColors.blackBg,
                                          ),
                                        )
                                      : Container(
                                          width: 90,
                                          height: 130,
                                          color: AppColors.blackBg,
                                        ),
                                ),
                              ),
                            ],
                          ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        controller.trendingMovies.length > 3
                            ? 3
                            : controller.trendingMovies.length,
                        (index) {
                          final isActive = carouselIndex.value == index;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.yellow
                                  : AppColors.borderDark,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.genres.length,
                    itemBuilder: (context, index) {
                      final isSelected =
                          controller.selectedGenreIndex.value == index;
                      return GestureDetector(
                        onTap: () => controller.selectGenre(index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.yellow
                                : AppColors.cardDark,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.yellow
                                  : AppColors.borderDark,
                            ),
                          ),
                          child: Text(
                            controller.genres[index].name,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.black
                                  : AppColors.lightGrey,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Trending now', style: TextStyle(color: AppColors.offWhite, fontSize: 18, fontWeight: FontWeight.w700,),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 215,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.trendingMovies.length,
                    itemBuilder: (context, index) {
                      final movie = controller.trendingMovies[index];
                      return GestureDetector(
                        onTap: () => Get.toNamed(
                          AppRoutes.movieDetail,
                          arguments: movie.id,
                        ),
                        child: Container(
                          width: 130,
                          margin: const EdgeInsets.only(right: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: movie.posterUrl.isNotEmpty
                                        ? Image.network(
                                            movie.posterUrl,
                                            width: 130,
                                            height: 165,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Container(
                                              width: 130,
                                              height: 165,
                                              color: AppColors.cardDark,
                                            ),
                                          )
                                        : Container(
                                            width: 130,
                                            height: 165,
                                            color: AppColors.cardDark,
                                          ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.blackBg,
                                        borderRadius: BorderRadius.circular(6),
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
                                            movie.rating.toStringAsFixed(1),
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
                              const SizedBox(height: 6),
                              Text(
                                movie.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.offWhite,
                                  fontSize: 13,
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
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Popular', style: TextStyle(color: AppColors.offWhite, fontSize: 18,
                  fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.popularMovies.length,
                  itemBuilder: (context, index) {
                    final movie = controller.popularMovies[index];
                    return GestureDetector(
                      onTap: () => Get.toNamed(
                        AppRoutes.movieDetail,
                        arguments: movie.id,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.cardDark,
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
                                      height: 96,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 72,
                                        height: 96,
                                        color: AppColors.blackBg,
                                      ),
                                    )
                                  : Container(
                                      width: 72,
                                      height: 96,
                                      color: AppColors.blackBg,
                                    ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                          color: AppColors.blackBg,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.borderDark,
                                          ),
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
                                              movie.rating.toStringAsFixed(1),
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
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 38,
                              height: 38,
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.blackBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.borderDark,
                                ),
                              ),
                              child: SvgPicture.asset(
                                AppAssets.watchlistIcon,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.lightGrey,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (controller.isMoreLoading.value)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.yellow),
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

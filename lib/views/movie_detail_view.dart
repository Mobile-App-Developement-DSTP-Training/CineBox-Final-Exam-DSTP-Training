import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/movie_detail_controller.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';

class MovieDetailView extends StatefulWidget {
  final int movieId;

  const MovieDetailView({super.key, required this.movieId});

  @override
  State<MovieDetailView> createState() => _MovieDetailViewState();
}

class _MovieDetailViewState extends State<MovieDetailView> {
  final MovieDetailController controller = Get.put(MovieDetailController());

  final List<Color> _avatarColors = const [
    Color(0xFF334E7B),
    Color(0xFF6B427B),
    Color(0xFF2D6E66),
    Color(0xFF7A552A),
    Color(0xFF7B3348),
  ];

  @override
  void initState() {
    super.initState();
    controller.fetchMovieDetail(widget.movieId);
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  double _averageRating() {
    if (controller.reviews.isEmpty) {
      return controller.movie.value?.rating ?? 0.0;
    }
    final total = controller.reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / controller.reviews.length;
  }

  void _showWriteReviewDialog() {
    final TextEditingController commentController = TextEditingController();
    final RxInt selectedRating = 5.obs;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text(
          'Write a review',
          style: TextStyle(
            color: AppColors.offWhite,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  return IconButton(
                    onPressed: () => selectedRating.value = star,
                    icon: Icon(
                      Icons.star_rounded,
                      color: star <= selectedRating.value
                          ? AppColors.yellow
                          : AppColors.lightGrey,
                      size: 30,
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.blackBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: TextField(
                controller: commentController,
                maxLines: 3,
                style: const TextStyle(color: AppColors.offWhite, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Share your thoughts...',
                  hintStyle: TextStyle(color: AppColors.lightGrey),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.lightGrey),
            ),
          ),
          Obx(
            () => TextButton(
              onPressed: controller.isSubmittingReview.value
                  ? null
                  : () => controller.submitReview(
                        selectedRating.value,
                        commentController.text,
                      ),
              child: controller.isSubmittingReview.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: AppColors.yellow,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Submit',
                      style: TextStyle(
                        color: AppColors.yellow,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBg,
      body: Obx(() {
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
                    onPressed: () => controller.fetchMovieDetail(widget.movieId),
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

        final movie = controller.movie.value;
        if (movie == null) return const SizedBox();

        final avg = _averageRating();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 240,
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
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0x330F1117),
                                AppColors.blackBg,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          GestureDetector(
                            onTap: controller.toggleWatchlist,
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
                                controller.isInWatchlist.value
                                    ? AppAssets.watchlistYellowIcon
                                    : AppAssets.watchlistIcon,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: -20,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: movie.posterUrl.isNotEmpty
                              ? Image.network(
                                  movie.posterUrl,
                                  width: 105,
                                  height: 150,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 105,
                                    height: 150,
                                    color: AppColors.cardDark,
                                  ),
                                )
                              : Container(
                                  width: 105,
                                  height: 150,
                                  color: AppColors.cardDark,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                movie.title,
                                style: const TextStyle(
                                  color: AppColors.offWhite,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (movie.tagline.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  movie.tagline,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.lightGrey,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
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
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          color: AppColors.black,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          movie.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            color: AppColors.black,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (movie.voteCount > 0) ...[
                                    const SizedBox(width: 10),
                                    Text(
                                      '${movie.voteCount} votes',
                                      style: const TextStyle(
                                        color: AppColors.lightGrey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.cardDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderDark),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  AppAssets.clockIcon,
                                  width: 14,
                                  height: 14,
                                  colorFilter: const ColorFilter.mode(
                                    AppColors.yellow,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  movie.duration.isNotEmpty
                                      ? movie.duration
                                      : 'N/A',
                                  style: const TextStyle(
                                    color: AppColors.offWhite,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.cardDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderDark),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  color: AppColors.yellow,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${movie.year}',
                                  style: const TextStyle(
                                    color: AppColors.offWhite,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.cardDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderDark),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.language,
                                  color: AppColors.yellow,
                                  size: 14,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'English',
                                  style: TextStyle(
                                    color: AppColors.offWhite,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ...movie.genres.map(
                          (g) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x26F5B83D),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              g,
                              style: const TextStyle(
                                color: AppColors.yellow,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (movie.director.isNotEmpty)
                          Text(
                            'Directed by ${movie.director}',
                            style: const TextStyle(
                              color: AppColors.lightGrey,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Storyline',
                      style: TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      movie.storyline.isNotEmpty
                          ? movie.storyline
                          : 'No storyline available.',
                      style: const TextStyle(
                        color: AppColors.lightGrey,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    if (movie.cast.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      const Text(
                        'Cast',
                        style: TextStyle(
                          color: AppColors.offWhite,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: movie.cast.length,
                          itemBuilder: (context, index) {
                            final actor = movie.cast[index];
                            return Container(
                              width: 72,
                              margin: const EdgeInsets.only(right: 12),
                              child: Column(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: _avatarColors[
                                          index % _avatarColors.length],
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.yellow,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        _getInitials(actor),
                                        style: const TextStyle(
                                          color: AppColors.offWhite,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    actor,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.offWhite,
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
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Reviews',
                          style: TextStyle(
                            color: AppColors.offWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: _showWriteReviewDialog,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x26F5B83D),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.yellow),
                            ),
                            child: const Text(
                              '+ Write review',
                              style: TextStyle(
                                color: AppColors.yellow,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderDark),
                      ),
                      child: Row(
                        children: [
                          Text(
                            avg.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppColors.offWhite,
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    Icons.star_rounded,
                                    color: i < avg.round()
                                        ? AppColors.yellow
                                        : AppColors.borderDark,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Based on ${controller.reviews.length} reviews',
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
                    const SizedBox(height: 12),
                    if (controller.reviews.isEmpty)
                      const Text(
                        'No reviews yet. Be the first to review!',
                        style: TextStyle(
                          color: AppColors.lightGrey,
                          fontSize: 14,
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.reviews.length,
                        itemBuilder: (context, index) {
                          final r = controller.reviews[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.cardDark,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderDark),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: _avatarColors[
                                            (index + 2) % _avatarColors.length],
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          _getInitials(r.userName),
                                          style: const TextStyle(
                                            color: AppColors.offWhite,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        r.userName,
                                        style: const TextStyle(
                                          color: AppColors.offWhite,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: List.generate(
                                        5,
                                        (i) => Icon(
                                          Icons.star_rounded,
                                          color: i < r.rating
                                              ? AppColors.yellow
                                              : AppColors.borderDark,
                                          size: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  r.comment,
                                  style: const TextStyle(
                                    color: AppColors.lightGrey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: controller.isInWatchlist.value
                          ? 'Remove from Watchlist'
                          : 'Add to Watchlist',
                      onPressed: controller.toggleWatchlist,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

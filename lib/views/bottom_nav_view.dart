import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import 'home_view.dart';
import 'profile_view.dart';
import 'search_view.dart';
import 'watchlist_view.dart';

class BottomNavView extends StatelessWidget {
  BottomNavView({super.key});

  final RxInt currentIndex = 0.obs;

  final List<Widget> pages = [
    HomeView(),
    SearchView(),
    WatchlistView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.blackBg,
        body: pages[currentIndex.value],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex.value,
          onTap: (index) => currentIndex.value = index,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.cardDark,
          selectedItemColor: AppColors.yellow,
          unselectedItemColor: AppColors.lightGrey,
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.homeIcon,
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(
                  currentIndex.value == 0
                      ? AppColors.yellow
                      : AppColors.lightGrey,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.searchIcon,
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(
                  currentIndex.value == 1
                      ? AppColors.yellow
                      : AppColors.lightGrey,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.watchlistIcon,
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(
                  currentIndex.value == 2
                      ? AppColors.yellow
                      : AppColors.lightGrey,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Watchlist',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.profileIcon,
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(
                  currentIndex.value == 3
                      ? AppColors.yellow
                      : AppColors.lightGrey,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

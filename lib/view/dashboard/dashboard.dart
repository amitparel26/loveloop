import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/view/dashboard/tabs/chats/chats_tab.dart';
import 'package:love_loop/view/dashboard/tabs/discover/discover_tab.dart';
import 'package:love_loop/view/dashboard/tabs/likes/likes_tab.dart';
import 'package:love_loop/view/dashboard/tabs/profile/profile_tab.dart';
import 'package:love_loop/view_models/dashboard_provider.dart';
import 'package:love_loop/view_models/likes_provider.dart';
import 'package:love_loop/view_models/matches_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final plan = context.read<SubscriptionProvider>().plan;
      context.read<MatchesProvider>().loadMatches();
      context.read<LikesProvider>().loadLikes(plan: plan);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final unread = context.select<MatchesProvider, int>((p) => p.totalUnread);
    final likesCount =
        context.select<LikesProvider, int>((p) => p.likes.length);

    return Scaffold(
      backgroundColor: AppColours.colorWhite,
      body: IndexedStack(
        index: dashboard.selectedIndex,
        children: const [
          DiscoverTab(),
          LikesTab(),
          ChatsTab(),
          ProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: AppColours.primaryLight,
          labelTextStyle: WidgetStateProperty.all(
              TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500)),
        ),
        child: NavigationBar(
          height: 64.h.clamp(56.0, 80.0).toDouble(),
          backgroundColor: AppColours.colorWhite,
          surfaceTintColor: AppColours.colorWhite,
          selectedIndex: dashboard.selectedIndex,
          onDestinationSelected: dashboard.changeTab,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.local_fire_department_outlined),
              selectedIcon: const Icon(Icons.local_fire_department,
                  color: AppColours.primary),
              label: StringConstants.tabDiscover.tr(),
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: likesCount > 0,
                label: Text('$likesCount'),
                backgroundColor: AppColours.premiumPlanColor,
                child: const Icon(Icons.favorite_border),
              ),
              selectedIcon:
                  const Icon(Icons.favorite, color: AppColours.primary),
              label: StringConstants.tabLikes.tr(),
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                backgroundColor: AppColours.primary,
                child: const Icon(Icons.chat_bubble_outline),
              ),
              selectedIcon:
                  const Icon(Icons.chat_bubble, color: AppColours.primary),
              label: StringConstants.tabChats.tr(),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person, color: AppColours.primary),
              label: StringConstants.tabProfile.tr(),
            ),
          ],
        ),
      ),
    );
  }
}

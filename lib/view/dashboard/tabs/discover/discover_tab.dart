import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/brand_logo.dart';
import 'package:love_loop/common/widgets/common_retry_error_widget.dart';
import 'package:love_loop/common/widgets/no_data_found_widget.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/view/dashboard/tabs/discover/widgets/discover_action_buttons.dart';
import 'package:love_loop/view/dashboard/tabs/discover/widgets/swipe_card_stack.dart';
import 'package:love_loop/view_models/discover_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class DiscoverTab extends StatefulWidget {
  const DiscoverTab({super.key});

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  final SwipeCardController _cardController = SwipeCardController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscoverProvider>().loadFeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<DiscoverProvider>(builder: (context, provider, _) {
        final isEmpty = !provider.isLoading &&
            !provider.hasError &&
            provider.profiles.isEmpty;
        // the empty state is centred on the whole tab, like on the other
        // tabs, with the top bar drawn over it
        return Stack(fit: StackFit.expand, children: [
          if (isEmpty) Positioned.fill(child: _buildBody(context, provider)),
          Column(
            children: [
              _TopBar(
                  onFilterTap: () => provider.openFilters(context: context)),
              Expanded(
                  child: isEmpty
                      ? const SizedBox.shrink()
                      : _buildBody(context, provider)),
              if (provider.profiles.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: spacingMD.h),
                  child: DiscoverActionButtons(
                    onRewind: () => provider.rewind(context: context),
                    onNope: () => _cardController.swipe(SwipeAction.nope),
                    onSuperLike: () =>
                        _cardController.swipe(SwipeAction.superLike),
                    onLike: () => _cardController.swipe(SwipeAction.like),
                    onBoost: () => context
                        .read<SubscriptionProvider>()
                        .activateBoost(context: context),
                  ),
                ),
            ],
          ),
        ]);
      }),
    );
  }

  Widget _buildBody(BuildContext context, DiscoverProvider provider) {
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColours.primary));
    }
    if (provider.hasError) {
      return CommonRetryErrorWidget(onRetry: provider.loadFeed);
    }
    if (provider.profiles.isEmpty) {
      return NoDataFoundWidget(
        icon: Icons.travel_explore,
        title: StringConstants.noMoreProfiles.tr(),
        subtitle: StringConstants.noMoreProfilesHint.tr(),
        buttonText: StringConstants.changeFilters.tr(),
        onButtonTap: () => provider.openFilters(context: context),
      );
    }

    return Center(
      child: ConstrainedBox(
        // keeps a phone-like card on tablets / foldables
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacingMD.w),
          child: SwipeCardStack(
            profiles: provider.profiles,
            controller: _cardController,
            onWillSwipe: (action) =>
                provider.onWillSwipe(context: context, action: action),
            onSwiped: (profile, action) => provider.onSwiped(
                context: context, profile: profile, action: action),
            onOpenProfile: (profile) async {
              final action = await provider.openProfile(
                  context: context, profile: profile);
              if (action != null) _cardController.swipe(action);
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onFilterTap});

  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();
    final likesLeft = sub.likesLeft;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          spacingLG.w, spacingSM.h, spacingSM.w, spacingSM.h),
      child: Row(
        children: [
          const BrandLogo(size: 24),
          const Spacer(),
          if (sub.isBoostActive)
            Padding(
              padding: EdgeInsets.only(right: spacingSM.w),
              child: Icon(Icons.bolt, color: AppColours.boostColor),
            ),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: spacingSM.w, vertical: spacingXS.h),
            decoration: BoxDecoration(
              color: AppColours.primarySubtle,
              borderRadius: BorderRadius.circular(borderRadiusMax),
            ),
            child: Text(
              likesLeft == null
                  ? StringConstants.unlimitedLikes.tr()
                  : StringConstants.likesLeft.tr(args: ['$likesLeft']),
              style: textStylePrimary(tupleTextStyle: tupleSmallMedium),
            ),
          ),
          IconButton(
            onPressed: onFilterTap,
            icon:
                Icon(Icons.tune, color: AppColours.textLabelColor, size: 26.r),
          ),
        ],
      ),
    );
  }
}

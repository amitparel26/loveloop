import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/common_retry_error_widget.dart';
import 'package:love_loop/common/widgets/no_data_found_widget.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view/dashboard/tabs/likes/widgets/like_grid_tile.dart';
import 'package:love_loop/view_models/likes_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class LikesTab extends StatefulWidget {
  const LikesTab({super.key});

  @override
  State<LikesTab> createState() => _LikesTabState();
}

class _LikesTabState extends State<LikesTab> {
  SubscriptionPlanType? _loadedForPlan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // reload when the plan changes (e.g. Free -> Premium unblurs everything)
    final plan = Provider.of<SubscriptionProvider>(context).plan;
    if (_loadedForPlan != null && _loadedForPlan != plan) {
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => context.read<LikesProvider>().loadLikes(plan: plan));
    }
    _loadedForPlan = plan;
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();
    return SafeArea(
      bottom: false,
      child: Consumer<LikesProvider>(builder: (context, provider, _) {
        final isEmpty =
            !provider.isLoading && !provider.hasError && provider.likes.isEmpty;
        // the empty state is centred on the whole tab, like on the other
        // tabs, with the header drawn over it
        return Stack(fit: StackFit.expand, children: [
          if (isEmpty)
            Positioned.fill(child: _buildBody(context, provider, sub)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                    spacingXL.w, spacingLG.h, spacingXL.w, spacingXS.h),
                child: Text(StringConstants.likesYouTitle.tr(),
                    style: textStyleHeading(tupleTextStyle: tupleHeading4)),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacingXL.w),
                child: Text(
                  StringConstants.likesCount
                      .tr(args: ['${provider.likes.length}']),
                  style: textStyleLight(tupleTextStyle: tuplePRegular),
                ),
              ),
              if (provider.likes.isNotEmpty && !sub.plan.canSeeLikesForFree)
                _PlanBanner(plan: sub.plan),
              Expanded(
                  child: isEmpty
                      ? const SizedBox.shrink()
                      : _buildBody(context, provider, sub)),
            ],
          ),
        ]);
      }),
    );
  }

  Widget _buildBody(
      BuildContext context, LikesProvider provider, SubscriptionProvider sub) {
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColours.primary));
    }
    if (provider.hasError) {
      return CommonRetryErrorWidget(
          onRetry: () => provider.loadLikes(plan: sub.plan));
    }
    if (provider.likes.isEmpty) {
      return RefreshIndicator(
        color: AppColours.primary,
        onRefresh: () => provider.loadLikes(plan: sub.plan),
        // fills the space below the header so the empty state is centred,
        // and still scrolls so pull-to-refresh works
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: NoDataFoundWidget(
                title: StringConstants.noLikesYet.tr(),
                subtitle: StringConstants.noLikesYetHint.tr(),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColours.primary,
      onRefresh: () => provider.loadLikes(plan: sub.plan),
      child: GridView.builder(
        padding: EdgeInsets.all(spacingLG.w),
        itemCount: provider.likes.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: ResponsiveUtils.gridColumns(context),
          crossAxisSpacing: spacingMD.w,
          mainAxisSpacing: spacingMD.w,
          childAspectRatio: 0.68,
        ),
        itemBuilder: (context, index) {
          final like = provider.likes[index];
          return LikeGridTile(
            like: like,
            plan: sub.plan,
            isUnlocking: provider.unlockingLikeId == like.id,
            onTap: () => provider.onLikeTap(context: context, like: like),
            onMatch: () => provider.likeBack(context: context, like: like),
            onPass: () => provider.pass(like: like),
          );
        },
      ),
    );
  }
}

class _PlanBanner extends StatelessWidget {
  const _PlanBanner({required this.plan});

  final SubscriptionPlanType plan;

  @override
  Widget build(BuildContext context) {
    final isPayPerMatch = plan == SubscriptionPlanType.payPerMatch;
    final price = formatPrice(SubscriptionRules.payPerMatchPrice);
    return GestureDetector(
      onTap: () =>
          context.read<SubscriptionProvider>().openPlans(context: context),
      child: Container(
        margin: EdgeInsets.fromLTRB(spacingLG.w, spacingMD.h, spacingLG.w, 0),
        padding: EdgeInsets.all(spacingMD.r),
        decoration: BoxDecoration(
          gradient: isPayPerMatch
              ? AppColours.payPerMatchGradient
              : AppColours.goldGradient,
          borderRadius: BorderRadius.circular(borderRadiusLg),
        ),
        child: Row(
          children: [
            Icon(
                isPayPerMatch
                    ? Icons.lock_open_rounded
                    : Icons.workspace_premium,
                color: Colors.white,
                size: 28.r),
            SizedBox(width: spacingMD.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPayPerMatch
                        ? StringConstants.unlockFor.tr(args: [price])
                        : StringConstants.seeWhoLikesYou.tr(),
                    style: textStyleWhite(tupleTextStyle: tuplePSemiBold),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    isPayPerMatch
                        ? StringConstants.featInstantMatch.tr()
                        : StringConstants.likesLockedFreeBody.tr(args: [price]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textStyleWhite(tupleTextStyle: tupleSmall),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

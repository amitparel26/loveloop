import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/common_app_bar.dart';
import 'package:love_loop/common/widgets/dialog/confirmation_dialog.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view/subscription/widgets/plan_card.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class SubscriptionView extends StatelessWidget {
  const SubscriptionView({super.key});

  Future<void> _onChoose(BuildContext context, SubscriptionProvider provider,
      SubscriptionPlanType plan) async {
    if (provider.isPremium && plan != SubscriptionPlanType.premiumMonthly) {
      final ok = await showConfirmationDialog(
        context: context,
        title: StringConstants.switchToPlan.tr(args: [plan.titleKey.tr()]),
        message: StringConstants.downgradeWarning.tr(),
        confirmText: StringConstants.switchToPlan.tr(args: [plan.titleKey.tr()]),
      );
      if (!ok || !context.mounted) return;
    }
    final changed = await provider.choosePlan(context: context, newPlan: plan);
    if (changed && context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    const freeLikes = '${SubscriptionRules.freeDailyLikes}';
    const ppmLikes = '${SubscriptionRules.payPerMatchDailyLikes}';
    final ppmPrice = formatPrice(SubscriptionRules.payPerMatchPrice);

    final plans = <PlanCardData>[
      PlanCardData(
        type: SubscriptionPlanType.free,
        price: formatPrice(0),
        priceSuffix: '',
        gradient: AppColours.brandGradient,
        icon: Icons.all_inclusive_rounded,
        features: [
          PlanFeature(StringConstants.featFreeLikes.tr(args: [freeLikes])),
          PlanFeature(StringConstants.featOneSuperLike.tr()),
          PlanFeature(StringConstants.featMatchAndChat.tr()),
          PlanFeature(StringConstants.featLikesBlurred.tr(), included: false),
          PlanFeature(StringConstants.featRewind.tr(), included: false),
        ],
      ),
      PlanCardData(
        type: SubscriptionPlanType.premiumMonthly,
        price: formatPrice(SubscriptionRules.premiumMonthlyPrice),
        priceSuffix: StringConstants.perMonth.tr(),
        gradient: AppColours.goldGradient,
        icon: Icons.workspace_premium,
        badge: StringConstants.mostPopular.tr(),
        features: [
          PlanFeature(StringConstants.featUnlimitedLikes.tr()),
          PlanFeature(StringConstants.featSeeLikes.tr()),
          PlanFeature(StringConstants.featRewind.tr()),
          PlanFeature(StringConstants.featFiveSuperLikes.tr()),
          PlanFeature(StringConstants.featBoost.tr()),
          PlanFeature(StringConstants.featNoAds.tr()),
        ],
      ),
      PlanCardData(
        type: SubscriptionPlanType.payPerMatch,
        price: ppmPrice,
        priceSuffix: StringConstants.perMatch.tr(),
        gradient: AppColours.payPerMatchGradient,
        icon: Icons.lock_open_rounded,
        badge: StringConstants.payOnlyForMatches.tr(),
        subtitle: StringConstants.noMonthlyFee.tr(),
        features: [
          PlanFeature(StringConstants.featPayPerUnlock.tr(args: [ppmPrice])),
          PlanFeature(StringConstants.featInstantMatch.tr()),
          PlanFeature(StringConstants.featMoreLikes.tr(args: [ppmLikes])),
          PlanFeature(StringConstants.featPayOnlyWhenYouWant.tr()),
          PlanFeature(StringConstants.featMatchAndChat.tr()),
        ],
      ),
    ];

    return Consumer<SubscriptionProvider>(builder: (context, provider, _) {
      return ModalProgressHUD(
        inAsyncCall: provider.isLoading,
        child: Scaffold(
          backgroundColor: AppColours.bgBodyColor,
          appBar: CommonAppBar(title: StringConstants.subscription.tr()),
          body: LayoutBuilder(builder: (context, constraints) {
            // side-by-side cards on wide screens, stacked on phones
            final wide = constraints.maxWidth >= 900;
            final cards = plans
                .map((p) => PlanCard(
                      data: p,
                      isCurrent: provider.plan == p.type,
                      onChoose: () => _onChoose(context, provider, p.type),
                    ))
                .toList();

            return ListView(
              padding: EdgeInsets.all(spacingLG.w),
              children: [
                Text(StringConstants.choosePlan.tr(),
                    textAlign: TextAlign.center,
                    style: textStyleHeading(tupleTextStyle: tupleHeading4)),
                SizedBox(height: spacingSM.h),
                Text(StringConstants.choosePlanSubtitle.tr(),
                    textAlign: TextAlign.center,
                    style: textStyleLight(tupleTextStyle: tuplePRegular)),
                SizedBox(height: spacingXL.h),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: cards
                        .map((c) => Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: spacingSM.w),
                                child: c,
                              ),
                            ))
                        .toList(),
                  )
                else
                  ResponsiveCenter(
                    child: Column(
                      children: cards
                          .map((c) => Padding(
                                padding: EdgeInsets.only(bottom: spacingLG.h),
                                child: c,
                              ))
                          .toList(),
                    ),
                  ),
              ],
            );
          }),
        ),
      );
    });
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/common_retry_error_widget.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/common/widgets/no_data_found_widget.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/utils/session_utils.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/dashboard_provider.dart';
import 'package:love_loop/view_models/matches_provider.dart';
import 'package:provider/provider.dart';

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<MatchesProvider>(builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
              child: CircularProgressIndicator(color: AppColours.primary));
        }
        if (provider.hasError) {
          return CommonRetryErrorWidget(onRetry: provider.loadMatches);
        }
        if (provider.matches.isEmpty) {
          return NoDataFoundWidget(
            icon: Icons.chat_bubble_outline,
            title: StringConstants.noMatchesYet.tr(),
            subtitle: StringConstants.noMatchesYetHint.tr(),
            buttonText: StringConstants.tabDiscover.tr(),
            onButtonTap: () => context.read<DashboardProvider>().changeTab(0),
          );
        }

        final newMatches = provider.newMatches;
        final conversations = provider.conversations;

        return RefreshIndicator(
          color: AppColours.primary,
          onRefresh: provider.loadMatches,
          child: ResponsiveCenter(
            maxWidth: 720,
            child: ListView(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      spacingXL.w, spacingLG.h, spacingXL.w, spacingMD.h),
                  child: Text(StringConstants.newMatches.tr(),
                      style:
                          textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
                ),
                if (newMatches.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: spacingXL.w),
                    child: Text(StringConstants.noMatchesYetHint.tr(),
                        style: textStyleLight(tupleTextStyle: tupleSmall)),
                  )
                else
                  SizedBox(
                    height: 150.h.clamp(130.0, 180.0).toDouble(),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: spacingLG.w),
                      itemCount: newMatches.length,
                      separatorBuilder: (_, __) => SizedBox(width: spacingMD.w),
                      itemBuilder: (context, i) => _NewMatchTile(
                        match: newMatches[i],
                        onTap: () => provider.openChat(
                            context: context, match: newMatches[i]),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      spacingXL.w, spacingXL.h, spacingXL.w, spacingSM.h),
                  child: Text(StringConstants.messages.tr(),
                      style:
                          textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
                ),
                if (conversations.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: spacingXL.w, vertical: spacingLG.h),
                    child: Text(StringConstants.noMessagesYet.tr(),
                        style: textStyleLight(tupleTextStyle: tuplePRegular)),
                  )
                else
                  ...conversations.map((m) => _ConversationTile(
                        match: m,
                        onTap: () =>
                            provider.openChat(context: context, match: m),
                      )),
                SizedBox(height: spacing2XL.h),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _NewMatchTile extends StatelessWidget {
  const _NewMatchTile({required this.match, required this.onTap});

  final MatchModel match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 92.w.clamp(80.0, 110.0).toDouble(),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomNetworkImage(
                    url: match.user?.mainPhoto,
                    borderRadius: BorderRadius.circular(borderRadiusMd),
                  ),
                  if (match.viaPayment)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          gradient: AppColours.payPerMatchGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock_open_rounded,
                            size: 12, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: spacingXS.h),
            Text(match.user?.firstName ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyleDark(tupleTextStyle: tupleSmallMedium)),
          ],
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.match, required this.onTap});

  final MatchModel match;
  final VoidCallback onTap;

  String _time(DateTime? t) {
    if (t == null) return '';
    final now = DateTime.now();
    if (now.difference(t).inDays == 0 && now.day == t.day) {
      return DateFormat('h:mm a').format(t);
    }
    return DateFormat('d MMM').format(t);
  }

  @override
  Widget build(BuildContext context) {
    final last = match.lastMessage;
    final mine = last?.senderId == SessionUtils.currentUserId;
    final unread = match.unreadCount > 0;

    return ListTile(
      onTap: onTap,
      contentPadding:
          EdgeInsets.symmetric(horizontal: spacingXL.w, vertical: spacingXS.h),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 28.r,
            backgroundColor: AppColours.bgBodyColor,
            child: ClipOval(
              child: CustomNetworkImage(
                  url: match.user?.mainPhoto, width: 56.r, height: 56.r),
            ),
          ),
          if (match.user?.isOnline == true)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 14.r,
                height: 14.r,
                decoration: BoxDecoration(
                  color: AppColours.likeColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(match.user?.firstName ?? '',
          style: textStyleDark(tupleTextStyle: tuplePSemiBold)),
      subtitle: Text(
        '${mine ? StringConstants.you.tr() : ''}${last?.text ?? ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: unread
            ? textStyleDark(tupleTextStyle: tupleSmallSemiBold)
            : textStyleLight(tupleTextStyle: tupleSmall),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_time(last?.sentAt),
              style: textStyleLight(tupleTextStyle: tupleExtraSmallRegular)),
          if (unread) ...[
            SizedBox(height: spacingXS.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              decoration: BoxDecoration(
                gradient: AppColours.brandGradient,
                borderRadius: BorderRadius.circular(borderRadiusMax),
              ),
              child: Text('${match.unreadCount}',
                  style:
                      textStyleWhite(tupleTextStyle: tupleExtraSmallSemiBold)),
            ),
          ],
        ],
      ),
    );
  }
}

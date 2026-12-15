import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/chat_message_model.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/chat_provider.dart';
import 'package:love_loop/view_models/discover_provider.dart';
import 'package:love_loop/view_models/matches_provider.dart';
import 'package:provider/provider.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  late MatchModel _match;
  late ChatProvider _chatProvider;
  late MatchesProvider _matchesProvider;
  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    _match = ModalRoute.of(context)!.settings.arguments as MatchModel;
    _chatProvider = context.read<ChatProvider>();
    _matchesProvider = context.read<MatchesProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chatProvider.open(_match);
    });
  }

  @override
  void dispose() {
    _chatProvider.close();
    // refresh unread counters / last message in the Chats tab
    _matchesProvider.loadMatches(silent: true);
    super.dispose();
  }

  Future<void> _onMenu(String value) async {
    final matchesProvider = context.read<MatchesProvider>();
    switch (value) {
      case 'profile':
        if (_match.user != null) {
          NavigatorUtils.navigatorUtilsInstance.navigatorPushedName(
              context, MyRoutes.profileDetailsScreen,
              dataToBeSend: ProfileDetailsArgs(profile: _match.user!));
        }
        break;
      case 'report':
        await matchesProvider.report(
            userId: _match.user?.id ?? '', reason: 'reported_from_chat');
        break;
      case 'unmatch':
        final ok =
            await matchesProvider.unmatch(context: context, match: _match);
        if (ok && mounted) Navigator.of(context).pop();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _match.user;
    return Scaffold(
      backgroundColor: AppColours.colorWhite,
      appBar: AppBar(
        backgroundColor: AppColours.colorWhite,
        surfaceTintColor: AppColours.colorWhite,
        elevation: 0.5,
        iconTheme: IconThemeData(color: AppColours.textDarkColor),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20.r,
              child: ClipOval(
                child: CustomNetworkImage(
                    url: user?.mainPhoto, width: 40.r, height: 40.r),
              ),
            ),
            SizedBox(width: spacingMD.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.firstName ?? '',
                      style: textStyleDark(tupleTextStyle: tuplePSemiBold)),
                  if (user?.isOnline == true)
                    Text(StringConstants.online.tr(),
                        style: textStyleSuccess(
                            tupleTextStyle: tupleExtraSmallRegular)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: _onMenu,
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'profile',
                  child: Text(StringConstants.viewProfile.tr())),
              PopupMenuItem(
                  value: 'report', child: Text(StringConstants.report.tr())),
              PopupMenuItem(
                  value: 'unmatch',
                  child: Text(StringConstants.unmatch.tr(),
                      style: TextStyle(color: AppColours.textDangerColor))),
            ],
          ),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: 760,
        child: Consumer<ChatProvider>(builder: (context, provider, _) {
          return Column(
            children: [
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: AppColours.primary))
                    : provider.messages.isEmpty
                        ? _EmptyChat(match: _match)
                        : ListView.builder(
                            controller: provider.scrollController,
                            padding: EdgeInsets.symmetric(
                                horizontal: spacingLG.w,
                                vertical: spacingLG.h),
                            itemCount: provider.messages.length,
                            itemBuilder: (_, i) {
                              final m = provider.messages[i];
                              return _Bubble(
                                  message: m, isMine: provider.isMine(m));
                            },
                          ),
              ),
              _Composer(provider: provider),
            ],
          );
        }),
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.match});

  final MatchModel match;

  @override
  Widget build(BuildContext context) {
    final date = match.matchedAt != null
        ? DateFormat('d MMM yyyy').format(match.matchedAt!)
        : '';
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing2XL.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(StringConstants.matchedOn.tr(args: [date]),
                style: textStyleLight(tupleTextStyle: tupleSmall)),
            SizedBox(height: spacingLG.h),
            CustomNetworkImage(
              url: match.user?.mainPhoto,
              width: 120.r,
              height: 160.r,
              borderRadius: BorderRadius.circular(borderRadiusLg),
            ),
            SizedBox(height: spacingLG.h),
            Text(
                StringConstants.sayHi.tr(args: [match.user?.firstName ?? '']),
                style: textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.isMine});

  final ChatMessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.72;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth.clamp(200.0, 520.0).toDouble()),
        margin: EdgeInsets.symmetric(vertical: spacingXS.h),
        padding:
            EdgeInsets.symmetric(horizontal: spacingMD.w, vertical: spacingSM.h),
        decoration: BoxDecoration(
          gradient: isMine ? AppColours.brandGradient : null,
          color: isMine ? null : AppColours.bgBodyColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(borderRadiusLg),
            topRight: const Radius.circular(borderRadiusLg),
            bottomLeft: Radius.circular(isMine ? borderRadiusLg : 4),
            bottomRight: Radius.circular(isMine ? 4 : borderRadiusLg),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(message.text ?? '',
                style: isMine
                    ? textStyleWhite(tupleTextStyle: tuplePRegular)
                    : textStyleDark(tupleTextStyle: tuplePRegular)),
            SizedBox(height: 2.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.sentAt != null
                      ? DateFormat('h:mm a').format(message.sentAt!)
                      : '',
                  style: TextStyle(
                      fontSize: 10.sp,
                      color: isMine
                          ? Colors.white70
                          : AppColours.textLightColor),
                ),
                if (isMine) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    switch (message.status) {
                      MessageStatus.sending => Icons.access_time,
                      MessageStatus.failed => Icons.error_outline,
                      MessageStatus.read => Icons.done_all,
                      MessageStatus.sent => Icons.done,
                    },
                    size: 12.r,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.provider});

  final ChatProvider provider;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(
            spacingMD.w, spacingSM.h, spacingSM.w, spacingSM.h),
        decoration: BoxDecoration(
          color: AppColours.colorWhite,
          border: Border(
              top: BorderSide(color: AppColours.borderSubtleLightColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: provider.messageController,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => provider.send(),
                style: textStyleDark(tupleTextStyle: tuplePRegular),
                decoration: InputDecoration(
                  hintText: StringConstants.typeMessage.tr(),
                  hintStyle: textStylePlaceHolder(tupleTextStyle: tuplePRegular),
                  filled: true,
                  fillColor: AppColours.bgBodyColor,
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: spacingLG.w, vertical: spacingSM.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadiusMax),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(width: spacingSM.w),
            GestureDetector(
              onTap: provider.send,
              child: Container(
                padding: EdgeInsets.all(spacingMD.r),
                decoration: BoxDecoration(
                  gradient: AppColours.brandGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.send_rounded, color: Colors.white, size: 20.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

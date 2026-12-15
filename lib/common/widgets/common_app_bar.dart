import 'package:flutter/material.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar(
      {super.key, required this.title, this.actions, this.showBack = true});

  final String title;
  final List<Widget>? actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColours.colorWhite,
      surfaceTintColor: AppColours.colorWhite,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: showBack,
      iconTheme: IconThemeData(color: AppColours.textDarkColor),
      title: Text(title,
          style: textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

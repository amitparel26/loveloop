import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:page_transition/page_transition.dart';

class NavigatorUtils {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final AppNavigatorObserver appNavigatorObserver =
      AppNavigatorObserver();

// used navigator to push new screen with route name whose route is defined in
  static final NavigatorUtils _navigatorUtils = NavigatorUtils();

  static NavigatorUtils get navigatorUtilsInstance => _navigatorUtils;

  // used navigator to push if you want enter animation
  Future<dynamic> navigatorPushedName(BuildContext? context, String name,
      {dataToBeSend = dynamic}) async {
    return await navigatorKey.currentState!.context.pushNamedTransition(
      routeName: name,
      type: PageTransitionType.rightToLeft,
      curve: Curves.ease,
      arguments: dataToBeSend,
    );
    // return await Navigator.of(context!).pushNamed(name, arguments: dataToBeSend);
  }

  // navigator_utils.dart
  Future navigatorPushAndRemoveUntil(
    BuildContext context,
    String routeName, {
    Object? dataToBeSend,
    bool Function(Route<dynamic>)? predicate,
  }) {
    return Navigator.of(context).pushNamedAndRemoveUntil(
      routeName,
      predicate ?? (route) => route.isFirst,
      arguments: dataToBeSend,
    );
  }

  // used navigator to push and replace screen if you want enter animation
  Future<dynamic> navigatorPushReplacementNamed(
      BuildContext context, String name,
      {dataToBeSend = dynamic}) async {
    return await Navigator.of(navigatorKey.currentState!.context)
        .pushReplacementNamed(name, arguments: dataToBeSend);
  }

  // used navigator to push and pop screen with exit animation
  Future<dynamic> navigatorPopAndPushNamed(BuildContext context, String name,
      {dataToBeSend = dynamic}) async {
    return await Navigator.popAndPushNamed(
        navigatorKey.currentState!.context, name,
        arguments: dataToBeSend);
  }

  // used to clear previous all stack and pushed new screen
  //(Route<dynamic> route) => false will make sure that all routes before the
  // pushed route be removed.
  Future<dynamic> navigatorClearStack(BuildContext context, String name,
      {dataToBeSend = dynamic}) async {
    return await Navigator.of(context).pushNamedAndRemoveUntil(
        name, (Route<dynamic> route) => false,
        arguments: dataToBeSend);
  }

  // used to push widgets
  navigatorPushDataWithWidget(BuildContext context, Widget widget) {
    Route route = MaterialPageRoute(builder: (BuildContext context) => widget);
    Navigator.push(context, route);
  }

  // used to clear stack with limit screen
  // if we have screen 1, screen 2 screen 3, screen 4 and i pushed screen 5 and remove until screen2 then stack will be
  // screen 1, screen 2, screen 5 -> it will remove screen 3 and 4
  Future<dynamic> navigatorClearStackWithLimit(BuildContext context,
      String pushedScreenName, String clearRouteUntilScreenName) async {
    return await Navigator.of(context).pushNamedAndRemoveUntil(
        pushedScreenName, ModalRoute.withName(clearRouteUntilScreenName));
  }

  // used navigator to pop screen if than screen can pop
  navigatorPopScreen(BuildContext context, {dataToBeSend = dynamic}) {
    if (Navigator.of(context).canPop()) {
      if (dataToBeSend != null) {
        Navigator.of(context).pop(dataToBeSend);
      } else {
        Navigator.of(context).pop();
      }
    } else {
      debugPrint("systemmm calll");
      SystemNavigator.pop();
    }
  }

  void navigatorPopMultiple(BuildContext context, int count, {dynamic data}) {
    int popCounter = 0;

    Navigator.popUntil(context, (route) {
      popCounter++;
      return popCounter > count; // pop count times
    });

    // send callback result if needed
    if (data != null) {
      Navigator.of(context).pop(data);
    }
  }

  // used navigator to pop screen with may be default function
  navigatorMayBePopScreen(BuildContext context, {dataToBeSend = Object}) {
    if (dataToBeSend != null) {
      Navigator.of(context).maybePop(dataToBeSend);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  // used to pop screen until pop screen
  navigatorPopUntil(BuildContext context, String popScreenTill) {
    Navigator.popUntil(
      context,
      ModalRoute.withName(popScreenTill),
    );
  }
}

class AppNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> _routes = [];

  List<Route<dynamic>> get routes => List.unmodifiable(_routes);

  String? get currentRouteName {
    if (_routes.isEmpty) return null;

    return _routes.last.settings.name;
  }

  bool containsRoute(String routeName) {
    return _routes.any(
      (route) => route.settings.name == routeName,
    );
  }

  @override
  void didPush(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didPush(route, previousRoute);

    _routes.add(route);

    debugPrint(
      'Navigator didPush: ${route.settings.name}',
    );
  }

  @override
  void didPop(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didPop(route, previousRoute);

    _routes.remove(route);

    debugPrint(
      'Navigator didPop: ${route.settings.name}',
    );
  }

  @override
  void didRemove(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didRemove(route, previousRoute);

    _routes.remove(route);

    debugPrint(
      'Navigator didRemove: ${route.settings.name}',
    );
  }

  @override
  void didReplace({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) {
    super.didReplace(
      newRoute: newRoute,
      oldRoute: oldRoute,
    );

    if (oldRoute != null) {
      _routes.remove(oldRoute);
    }

    if (newRoute != null) {
      _routes.add(newRoute);
    }

    debugPrint(
      'Navigator didReplace: '
      '${oldRoute?.settings.name} -> ${newRoute?.settings.name}',
    );
  }


}

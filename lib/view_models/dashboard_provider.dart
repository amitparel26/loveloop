import 'package:flutter/material.dart';

class DashboardProvider with ChangeNotifier {
  int selectedIndex = 0;

  void changeTab(int index) {
    if (index == selectedIndex) return;
    selectedIndex = index;
    notifyListeners();
  }
}

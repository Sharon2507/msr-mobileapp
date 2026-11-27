import 'package:flutter/foundation.dart';

class NavProvider extends ChangeNotifier {
  int currentIndex = 0;

  void setIndex(int index) {
    if (index == currentIndex) return;
    currentIndex = index;
    notifyListeners();
  }
}

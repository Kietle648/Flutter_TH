import 'package:flutter/material.dart';

class ReadingProvider extends ChangeNotifier {
  int currentPage = 0;          // trang đang đọc
  double fontSize = 18;         // cỡ chữ
  bool isDarkMode = false;      // chế độ tối
  
  void setPage(int page) {
    currentPage = page;
    notifyListeners();
  }

  void increaseFont() {
    fontSize += 2;
    notifyListeners();
  }

  void decreaseFont() {
    if (fontSize > 12) fontSize -= 2;
    notifyListeners();
  }

  void toggleDarkMode() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }
}

// lib/providers/theme_provider.dart
// Quản lý theme sáng/ tối
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. "Bộ não" quản lý theme
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system; // Mặc định là 'Theo hệ thống'
  
  // Key để lưu vào bộ nhớ
  static const String _themeKey = 'theme_mode_key';

  // Getter để các widget khác có thể "đọc" theme hiện tại
  ThemeMode get themeMode => _themeMode;

  // Constructor: Hàm này chạy ngay khi 'ThemeProvider' được tạo
  ThemeProvider() {
    // Ngay khi khởi động, cố gắng tải cài đặt đã lưu
    _loadThemeMode();
  }

  // 2. Hàm TẢI (Load) cài đặt từ bộ nhớ
  void _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    // Đọc cài đặt. Nếu không có (lần đầu mở app), dùng 0 (là ThemeMode.system)
    final int themeIndex = prefs.getInt(_themeKey) ?? 0;
    
    _themeMode = ThemeMode.values[themeIndex];
    notifyListeners(); // Thông báo cho app "vẽ" lại với theme mới
  }

  // 3. Hàm LƯU (Save) và CẬP NHẬT
  void setThemeMode(ThemeMode mode) async {
    _themeMode = mode; // Cập nhật trạng thái trong bộ não
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index); // Lưu lại lựa chọn
    
    notifyListeners(); // Thông báo cho app "vẽ" lại
  }
}
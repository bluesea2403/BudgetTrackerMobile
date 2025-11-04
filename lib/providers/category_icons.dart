// lib/providers/category_icons.dart
import 'package:flutter/material.dart';
// Hỗ trợ icon danh mục
// Hàm helper để lấy IconData từ tên danh mục
IconData getCategoryIcon(String categoryName) {
  switch (categoryName.toLowerCase()) {
    case 'ăn uống':
      return Icons.fastfood_outlined;
    case 'di chuyển':
      return Icons.directions_car_outlined;
    case 'giải trí':
      return Icons.sports_esports_outlined;
    case 'hóa đơn':
      return Icons.receipt_long_outlined;
    case 'mua sắm':
      return Icons.shopping_bag_outlined;
    case 'khác':
      return Icons.category_outlined;
    case 'lương':
      return Icons.payments_outlined;
    case 'đầu tư':
      return Icons.trending_up_outlined;
    case 'giải thưởng':
      return Icons.emoji_events_outlined;
    case 'thêm': // Dành cho nút "Thêm danh mục"
      return Icons.add_circle_outline;
    case 'xóa': // Dành cho nút "Xóa danh mục"
      return Icons.remove_circle_outline;
    default:
      return Icons.label_outline; // Icon mặc định nếu không tìm thấy
  }
}

// Map các màu sắc cho icon (tùy chọn, để đẹp hơn)
Color getCategoryColor(String categoryName, {bool isExpense = true}) {
  if (isExpense) {
    switch (categoryName.toLowerCase()) {
      case 'ăn uống': return Colors.orange;
      case 'di chuyển': return Colors.blueAccent;
      case 'giải trí': return Colors.purple;
      case 'hóa đơn': return Colors.red;
      case 'mua sắm': return Colors.teal;
      default: return Colors.grey;
    }
  } else { // Thu nhập
    switch (categoryName.toLowerCase()) {
      case 'lương': return Colors.green;
      case 'đầu tư': return Colors.lightBlue;
      case 'giải thưởng': return Colors.amber;
      default: return Colors.grey;
    }
  }
}

// lib/models/budget_model.dart
// Ngân sách
import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetModel {
  final String id;        // ID của tài liệu trên Firestore
  final String category;  // Danh mục
  final double limitAmount; // Hạn mức
  
  BudgetModel({
    required this.id,
    required this.category,
    required this.limitAmount,
  });

  // Factory constructor để tạo BudgetModel từ tài liệu Firestore
  factory BudgetModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return BudgetModel(
      id: doc.id,
      category: data['category'] ?? 'Khác',
      limitAmount: (data['limitAmount'] ?? 0).toDouble(),
    );
  }

  // Phương thức để chuyển đổi BudgetModel thành một Map
  // (Hữu ích khi ghi dữ liệu lên Firestore)
  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'limitAmount': limitAmount,
    };
  }
}
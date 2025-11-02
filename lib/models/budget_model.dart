// lib/models/budget_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetModel {
  final String id;        // ID của tài liệu trên Firestore
  final String category;  // Danh mục (Vd: "Ăn uống")
  final double limitAmount; // Hạn mức (Vd: 1000000)
  
  // (Chúng ta có thể thêm 'tháng', 'năm' sau, giờ hãy làm đơn giản)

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
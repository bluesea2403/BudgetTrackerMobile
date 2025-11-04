// lib/models/transaction_model.dart
// Giao dịch
// Giao dịch gần đây
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore để dùng Timestamp

class TransactionModel {
  final String id;
  final String title;       // Tên giao dịch (vd: "Ăn trưa", "Lương tháng 10")
  final double amount;      // Số tiền
  final DateTime date;      // Ngày giao dịch
  final bool isExpense;     // Là chi tiêu (true) hay thu nhập (false)
  final String category;    // Danh mục (vd: "Ăn uống", "Di chuyển")

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.isExpense,
    required this.category,
  });

  // Factory constructor để tạo TransactionModel từ tài liệu Firestore
  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return TransactionModel(
      id: doc.id,
      title: data['title'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      // Chuyển đổi Timestamp của Firestore sang DateTime của Dart
      date: (data['date'] as Timestamp).toDate(), 
      isExpense: data['isExpense'] ?? true,
      category: data['category'] ?? 'Khác',
    );
  }
 
  // Phương thức để chuyển đổi TransactionModel thành một Map
  // (Hữu ích khi ghi dữ liệu lên Firestore)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'date': Timestamp.fromDate(date), // Chuyển DateTime sang Timestamp
      'isExpense': isExpense,
      'category': category,
    };
  }
}
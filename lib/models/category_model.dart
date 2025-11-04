import 'package:cloud_firestore/cloud_firestore.dart';
// Danh mục, phông bạt
class CategoryModel {
  final String id;        // Tên (Vd: "Ăn uống", "Lương")
  final String name;      // Tên (Vd: "Ăn uống")
  final bool isExpense; // Là chi tiêu (true) hay thu nhập (false)

  CategoryModel({
    required this.id,
    required this.name,
    required this.isExpense,
  });

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      name: data['name'] ?? '',
      isExpense: data['isExpense'] ?? true,
    );
  }
  
  // (Bắt buộc phải có để 'withConverter' trong service hoạt động)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'isExpense': isExpense,
    };
  }
}


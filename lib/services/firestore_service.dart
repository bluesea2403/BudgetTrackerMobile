// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';

class FirestoreService {
  // 1. Lấy instance (kết nối) tới Firestore
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late final CollectionReference _transactionsRef;
  late final CollectionReference _budgetsRef;
  late final CollectionReference _categoriesRef;

  FirestoreService() {
    // Khởi tạo tham chiếu
    _transactionsRef = _db.collection('transactions');
    _budgetsRef = _db.collection('budgets');
    _categoriesRef = _db.collection('categories');
  }

  // 3. HÀM LẤY DỮ LIỆU (READ)
  // Chúng ta dùng Stream để lắng nghe dữ liệu "live"
  // Bất cứ khi nào dữ liệu trên server thay đổi, StreamBuilder sẽ tự động cập nhật UI
  Stream<List<TransactionModel>> getTransactions() {
    return _transactionsRef
        .orderBy('date', descending: true) // Sắp xếp theo ngày, mới nhất lên đầu
        .snapshots() // snapshots() trả về một Stream<QuerySnapshot>
        .map((snapshot) {
      // Dùng .map để biến đổi Stream<QuerySnapshot> thành Stream<List<TransactionModel>>
      return snapshot.docs.map((doc) {
        // Dùng factory constructor 'fromFirestore' mà chúng ta đã tạo
        return TransactionModel.fromFirestore(doc);
      }).toList();
    });
  }

  // 4. HÀM THÊM GIAO DỊCH (CREATE)
  // Chúng ta không cần truyền ID, Firestore sẽ tự tạo
  Future<void> addTransaction(String title, double amount, DateTime date,
      bool isExpense, String category) {
    
    // add() sẽ tự động tạo một Document ID ngẫu nhiên
    return _transactionsRef.add({
      'title': title,
      'amount': amount,
      'date': Timestamp.fromDate(date), // Chuyển DateTime sang Timestamp của Firestore
      'isExpense': isExpense,
      'category': category,
    });
  }

  // 5. HÀM XÓA GIAO DỊCH (DELETE)
  // Chúng ta cần Document ID để biết xóa cái nào
  Future<void> deleteTransaction(String id) {
    return _transactionsRef.doc(id).delete();
  }
  // 6. HÀM CẬP NHẬT GIAO DỊCH (UPDATE)
  Future<void> updateTransaction(String id, String title, double amount,
      DateTime date, bool isExpense, String category) {
    
    // update() sẽ tìm tài liệu có 'id' và cập nhật nội dung
    return _transactionsRef.doc(id).update({
      'title': title,
      'amount': amount,
      'date': Timestamp.fromDate(date), // Nhớ chuyển sang Timestamp
      'isExpense': isExpense,
      'category': category,
    });
  }
  // 7. HÀM LẤY DANH SÁCH NGÂN SÁCH (READ)
Stream<List<BudgetModel>> getBudgets() {
  return _budgetsRef
      .snapshots() // Lắng nghe "live"
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return BudgetModel.fromFirestore(doc);
    }).toList();
  });
}

// 8. HÀM THÊM NGÂN SÁCH (CREATE)
Future<void> addBudget(String category, double limitAmount) {
  // Chúng ta dùng set() với ID là tên danh mục
  // để đảm bảo mỗi danh mục chỉ có 1 ngân sách
  // Vd: 'Ăn uống' sẽ là ID
  return _budgetsRef.doc(category).set({
    'category': category,
    'limitAmount': limitAmount,
  });
}

// 9. HÀM XÓA NGÂN SÁCH (DELETE)
Future<void> deleteBudget(String categoryId) {
  // Xóa tài liệu bằng ID (chính là tên danh mục)
  return _budgetsRef.doc(categoryId).delete();
}
// 10. LẤY DANH SÁCH DANH MỤC (THEO LOẠI)
Stream<List<CategoryModel>> getCategories(bool isExpense) {
  return _categoriesRef
      .where('isExpense', isEqualTo: isExpense) // Lọc (Chi phí/Thu nhập)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return CategoryModel.fromFirestore(doc);
    }).toList();
  });
}

// 11. THÊM DANH MỤC MỚI
Future<void> addCategory(String name, bool isExpense) {
  // Dùng tên làm ID để tránh trùng lặp
  final docId = name.trim();
  if (docId.isEmpty) return Future.value(); // Không làm gì nếu tên rỗng

  return _categoriesRef.doc(docId).set({
    'name': name,
    'isExpense': isExpense,
  });
}

// 12. XÓA DANH MỤC
Future<void> deleteCategory(String id) {
  return _categoriesRef.doc(id).delete();
}
}	
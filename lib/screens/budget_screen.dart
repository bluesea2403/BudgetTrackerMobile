// lib/screens/budget_screen.dart
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../services/firestore_service.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import 'package:intl/intl.dart'; // Cần để định dạng tiền
import 'package:flutter_slidable/flutter_slidable.dart';
import '../providers/category_icons.dart';
import 'package:provider/provider.dart';
// Màn hình ngân sách 
// Sử dụng StreamBuilder lồng StreamBuilder để vừa lấy Ngân Sách, vừa lấy Giao dịch
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  // Hàm helper để định dạng tiền
  String _formatCurrency(double amount) {
    return NumberFormat.compactCurrency(locale: 'vi_VN', symbol: 'đ')
        .format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);
    // === BƯỚC 1: ĐÃ XÓA SCAFFOLD VÀ FAB ===
    // CHỈ TRẢ VỀ STREAMBUILDER
    return StreamBuilder<List<BudgetModel>>(
      stream: firestoreService.getBudgets(),
      builder: (context, budgetSnapshot) {
        if (budgetSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!budgetSnapshot.hasData || budgetSnapshot.data!.isEmpty) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Con Heo Ani...
        Lottie.asset(
          'assets/animations/piggy_bank.json', // File con heo
          height: 200, // Chiều cao animation
        ),
        const SizedBox(height: 16),
        const Text(
          'Chưa có Ngân Sách nào',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Hãy nhấn "+" để thêm hạn mức chi tiêu\ncho các danh mục của bạn.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      ],
    ),
  );
}

        final budgets = budgetSnapshot.data!;

        // 2. StreamBuilder "CON": Lấy TẤT CẢ Giao Dịch (Transactions)
        return StreamBuilder<List<TransactionModel>>(
          stream: firestoreService.getTransactions(),
          builder: (context, transactionSnapshot) {
            if (transactionSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final allTransactions = transactionSnapshot.data ?? [];

            // 3. Hiển thị danh sách Ngân Sách
            return ListView.builder(
              itemCount: budgets.length,
              itemBuilder: (context, index) {
                final budget = budgets[index];

                // (Toàn bộ logic TÍNH TOÁN và UI Card giữ nguyên)
                final relevantTransactions = allTransactions.where((tx) =>
                    tx.isExpense && tx.category == budget.category);
                double currentSpending = 0.0;
                for (var tx in relevantTransactions) {
                  currentSpending += tx.amount;
                }
                double percent = 0.0;
                if (budget.limitAmount > 0) {
                  percent = currentSpending / budget.limitAmount;
                }
                if (percent > 1) {
                  percent = 1.0;
                }
                
                return _buildBudgetCard(
                  context,
                  budget,
                  currentSpending,
                  percent,
                );
              },
            );
          },
        );
      },
    );
  }
  
  // Widget helper để "vẽ" một Card ngân sách (Giữ nguyên)
  Widget _buildBudgetCard(BuildContext context, BudgetModel budget,
      double currentSpending, double percent) {
    final bool isOverBudget = currentSpending > budget.limitAmount;
    final Color progressColor = isOverBudget ? Colors.redAccent : Colors.blue;

    // 1. BỌC BẰNG SLIDABLE
    return Slidable(
      key: ValueKey(budget.id), // Key để Flutter nhận diện item

      // 2. THÊM HÀNH ĐỘNG (GIỐNG HOMESCREEN)
      endActionPane: ActionPane(
        motion: const ScrollMotion(), // Hiệu ứng trượt
        children: [
          // (Chúng ta sẽ bỏ qua "Sửa" vì chưa làm form Sửa Ngân Sách)
          
          // NÚT XÓA (DELETE)
          SlidableAction(
            onPressed: (ctx) {
              // TODO: Thêm xác nhận trước khi xóa
              FirestoreService().deleteBudget(budget.id);
            },
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Xóa',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),

      // 3. CARD NỘI DUNG
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dòng 1: Tên Danh Mục (ĐÃ XÓA NÚT XÓA)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  
                  Row(
                  children: [
                    CircleAvatar(
                      radius: 22, // Kích thước (22)
                      backgroundColor: getCategoryColor(budget.category, isExpense: true).withAlpha(26),
                      child: Icon(
                        getCategoryIcon(budget.category), // <-- Gọi hàm helper
                        color: getCategoryColor(budget.category, isExpense: true),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12), // Khoảng cách
                    Text(
                      budget.category, // Vd: "Ăn uống"
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                ],
              ),
            const SizedBox(height: 16),

            // Dòng 2: Thanh tiến trình (Progress Bar)
            // Tính toán % đã tiêu và "vẽ" thanh tiến trình
            LinearPercentIndicator(
              percent: percent, // % (vd: 0.5)
              lineHeight: 20.0,
              animation: true,
              barRadius: const Radius.circular(10),
              backgroundColor: Colors.grey[300],
              progressColor: progressColor, // Màu xanh hoặc đỏ
              center: Text(
                '${(percent * 100).toStringAsFixed(0)}%', // Vd: "50%"
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 2)],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Dòng 3: Hiển thị số tiền (Đã tiêu / Hạn mức)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatCurrency(currentSpending), // Vd: 500 N đ
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: progressColor, // Màu xanh hoặc đỏ
                  ),
                ),
                Text(
                  '/ ${_formatCurrency(budget.limitAmount)}', // Vd: / 1 Tr đ
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
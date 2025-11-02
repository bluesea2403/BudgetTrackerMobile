// lib/widgets/balance_summary_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class BalanceSummaryCard extends StatelessWidget {
  final List<TransactionModel> transactions;

  const BalanceSummaryCard({super.key, required this.transactions});

  // Hàm định dạng tiền tệ
  String _formatCurrency(double amount) {
    return NumberFormat.compactCurrency(locale: 'vi_VN', symbol: 'đ')
        .format(amount);
  }

  @override
  Widget build(BuildContext context) {
    // 1. Tính toán
    double totalIncome = 0.0;
    double totalExpense = 0.0;

    // Dùng vòng lặp for-each để duyệt qua danh sách
    for (var tx in transactions) {
      if (tx.isExpense) {
        totalExpense += tx.amount; // Cộng vào chi tiêu
      } else {
        totalIncome += tx.amount; // Cộng vào thu nhập
      }
    }

    final double balance = totalIncome - totalExpense; // Tính số dư

    // 2. Xây dựng giao diện
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Dòng Số Dư (Quan trọng nhất)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Số Dư Hiện Tại:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  _formatCurrency(balance),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    // Nếu số dư âm thì màu đỏ, dương thì màu xanh
                    color: balance < 0 ? Colors.redAccent : Colors.green[700],
                  ),
                ),
              ],
            ),
            const Divider(height: 20, thickness: 1),
            // Dòng Thu nhập
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng Thu Nhập:', style: TextStyle(fontSize: 16)),
                Text(
                  _formatCurrency(totalIncome),
                  style: const TextStyle(fontSize: 16, color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Dòng Chi tiêu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng Chi Tiêu:', style: TextStyle(fontSize: 16)),
                Text(
                  _formatCurrency(totalExpense),
                  style: const TextStyle(fontSize: 16, color: Colors.redAccent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
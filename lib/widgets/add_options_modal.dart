// lib/widgets/add_options_modal.dart

import 'package:flutter/material.dart';

class AddOptionsModal extends StatelessWidget {
  // 2 hàm này sẽ được truyền từ 'main_screen.dart'
  final VoidCallback onAddExpense; // Khi nhấn nút "Chi phí"
  final VoidCallback onAddIncome;  // Khi nhấn nút "Thu nhập"

  const AddOptionsModal({
    super.key,
    required this.onAddExpense,
    required this.onAddIncome,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Chỉ cao vừa đủ nội dung
        children: [
          // 1. "Tay kéo" (Drag handle)
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),

          // 2. Nút "Chi phí" (Expense)
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFDE8E8), // Màu nền đỏ nhạt
              child: Icon(Icons.trending_down, color: Colors.redAccent),
            ),
            title: const Text('Chi phí', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: onAddExpense, // Gọi hàm được truyền vào
          ),
          const Divider(),

          // 3. Nút "Thu nhập" (Income)
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE8F5E9), // Màu nền xanh nhạt
              child: Icon(Icons.trending_up, color: Colors.green),
            ),
            title: const Text('Thu nhập', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: onAddIncome, // Gọi hàm được truyền vào
          ),
          
          // (Chúng ta sẽ bỏ qua "Chuyển khoản" và "Ngân sách" để giữ đơn giản)
        ],
      ),
    );
  }
}
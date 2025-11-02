// lib/widgets/add_budget_sheet.dart

import 'package:flutter/material.dart';
import '../services/firestore_service.dart'; // Import service để gọi hàm add
import '../providers/category_icons.dart';


class AddBudgetSheet extends StatefulWidget {
  const AddBudgetSheet({super.key});

  @override
  State<AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<AddBudgetSheet> {
  final _amountController = TextEditingController();
  
  // Lấy danh sách danh mục (Tái sử dụng từ app)
  // Chúng ta chỉ đặt ngân sách cho CHI TIÊU
  final List<String> _expenseCategories = [
    'Ăn uống', 'Di chuyển', 'Giải trí', 'Hóa đơn', 'Mua sắm', 'Khác'
  ];
  late String _selectedCategory; // Biến lưu danh mục được chọn

  @override
  void initState() {
    super.initState();
    _selectedCategory = _expenseCategories.first; // Mặc định là "Ăn uống"
  }

  void _submitData() {
    final enteredAmount = double.tryParse(_amountController.text);

    if (enteredAmount == null || enteredAmount <= 0) {
      // Hiển thị lỗi nếu số tiền không hợp lệ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập một số tiền hợp lệ.')),
      );
      return;
    }

    // Gọi hàm service để thêm
    // (Chúng ta dùng _selectedCategory làm ID)
    FirestoreService().addBudget(_selectedCategory, enteredAmount);

    // Tự động đóng
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Padding để đẩy form lên trên bàn phím
      padding: EdgeInsets.only(
        top: 20,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Thêm Ngân Sách Mới',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          
          // === 1. "ĐỘ" LẠI DANH MỤC (THAY THẾ DROPDOWN) ===
      const Text(
        'Danh mục Chi Tiêu', // Tiêu đề mới
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 60, // Chiều cao cố định
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _expenseCategories.length, // Dùng list Chi tiêu
          itemBuilder: (context, index) {
            final category = _expenseCategories[index];
            final isSelected = _selectedCategory == category;

            // Luôn là 'true' (chi tiêu) cho Ngân sách
            final icon = getCategoryIcon(category); 
            final color = getCategoryColor(category, isExpense: true);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: ChoiceChip(
                avatar: CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  child: Icon(icon, color: color, size: 18),
                ),
                label: Text(category),
                selected: isSelected,
                selectedColor: color, // Dùng màu "xịn"
                labelStyle: TextStyle(
                  // Sửa lỗi chữ đen trên nền tối
                  color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                ),
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              ),
            );
          },
        ),
      ),
      // === KẾT THÚC "ĐỘ" ===
          
          const SizedBox(height: 16),

          // 2. TextField nhập Hạn mức
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Hạn mức (Số tiền)',
              hintText: 'Ví dụ: 1000000',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 24),

          // 3. Nút Thêm
          ElevatedButton(
            onPressed: _submitData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Lưu Ngân Sách', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
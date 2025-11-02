// lib/widgets/add_transaction_sheet.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart'; // <--- NHỚ IMPORT MODEL
import '../providers/category_icons.dart';

class AddTransactionSheet extends StatefulWidget {
  // === BẮT ĐẦU SỬA ===
  
  // 1. Thêm 2 tham số mới
  final TransactionModel? existingTransaction; // Chứa giao dịch cần sửa (nếu có)
  final Function(String id, String title, double amount, DateTime date, bool isExpense, String category)? onUpdateTransaction;
  
  // Tham số cũ
  final Function(String title, double amount, DateTime date, bool isExpense, String category) onAddTransaction;
  final bool defaultIsExpense;
  const AddTransactionSheet({
    super.key,
    required this.onAddTransaction,
    this.existingTransaction, // Thêm vào constructor
    this.onUpdateTransaction, // Thêm vào constructor
    required this.defaultIsExpense,
  });
  // === KẾT THÚC SỬA ===

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime? _selectedDate;
  bool _isExpense = true;
  String _selectedCategory = 'Ăn uống';
  final List<String> _expenseCategories = [
    'Ăn uống', 'Di chuyển', 'Giải trí', 'Hóa đơn', 'Mua sắm', 'Khác'
  ];
  final List<String> _incomeCategories = [
    'Lương', 'Thưởng', 'Thu nhập phụ', 'Khác'
  ];

  // === BẮT ĐẦU SỬA ===
  bool _isEditMode = false; // Biến để biết đang ở chế độ Sửa hay Thêm
  // === KẾT THÚC SỬA ===

  // === BẮT ĐẦU SỬA ===
  // 2. Dùng initState để đổ dữ liệu cũ vào form
  @override
  void initState() {
    super.initState();
    if (widget.existingTransaction != null) {
      // Nếu có giao dịch truyền vào -> Đây là chế độ SỬA
      _isEditMode = true;
      final tx = widget.existingTransaction!;
      
      _titleController.text = tx.title;
      _amountController.text = tx.amount.toStringAsFixed(0); // Bỏ phần .00
      _selectedDate = tx.date;
      _isExpense = tx.isExpense;
      _selectedCategory = tx.category;
    } else {
      // Không có -> Đây là chế độ THÊM MỚI
      _isEditMode = false;
      _selectedDate = DateTime.now();
      _isExpense = widget.defaultIsExpense;
      _selectedCategory = _isExpense ? _expenseCategories.first : _incomeCategories.first; // Mặc định category
    }
  }
  // === KẾT THÚC SỬA ===

  // === THAY HÀM CŨ BẰNG HÀM MỚI NÀY ===
  void _presentDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(), // Sửa lại: Dùng _selectedDate
      firstDate: DateTime(2023),
      lastDate: DateTime(2027), // Sửa lại: Cho phép chọn ngày tương lai
      builder: (BuildContext context, Widget? child) {
        // Tùy chỉnh theme cho DatePicker
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green, // Màu chủ đạo của DatePicker
              onPrimary: Colors.white, // Màu chữ trên primary
              onSurface: Colors.black, // Màu chữ trên surface (ví dụ: các ngày)
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.green, // Màu của nút "CANCEL", "OK"
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }
  IconData _getIconForCategory(String category, bool isExpense) {
    if (!isExpense) {
      switch (category) {
        case 'Lương': return Icons.payment;
        case 'Thưởng': return Icons.card_giftcard;
        case 'Thu nhập phụ': return Icons.work_history_outlined;
        default: return Icons.attach_money;
      }
    } else {
      switch (category) {
        case 'Ăn uống': return Icons.fastfood_outlined;
        case 'Di chuyển': return Icons.directions_car_filled_outlined;
        case 'Giải trí': return Icons.sports_esports_outlined;
        case 'Hóa đơn': return Icons.receipt_long_outlined;
        case 'Mua sắm': return Icons.shopping_bag_outlined;
        default: return Icons.sell_outlined;
      }
    }
  }

  // === KẾT THÚC THAY THẾ ===

  // === BẮT ĐẦU SỬA ===
  // 3. Sửa lại hàm Submit
  void _submitData() {
    final enteredTitle = _titleController.text;
    final enteredAmount = double.tryParse(_amountController.text);

    // Kiểm tra dữ liệu hợp lệ (như cũ)
    if (enteredTitle.isEmpty || enteredAmount == null || enteredAmount <= 0 || _selectedDate == null) {
      return;
    }

    if (_isEditMode) {
      // Gọi callback SỬA
      widget.onUpdateTransaction?.call(
        widget.existingTransaction!.id, // Cần ID để biết sửa cái nào
        enteredTitle,
        enteredAmount,
        _selectedDate!,
        _isExpense,
        _selectedCategory,
        
      );
    } else {
      // Gọi callback THÊM (như cũ)
      widget.onAddTransaction(
        enteredTitle,
        enteredAmount,
        _selectedDate!,
        _isExpense,
        _selectedCategory,
      );
    }

    // Tự động đóng bottom sheet
    Navigator.of(context).pop();
  }
  // === KẾT THÚC SỬA ===

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  // lib/widgets/add_transaction_sheet.dart

  // === THAY THẾ TOÀN BỘ HÀM build() CŨ BẰNG HÀM NÀY ===
  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomPadding = mediaQuery.viewInsets.bottom;
    final categories = _isExpense ? _expenseCategories : _incomeCategories;

    // Đảm bảo _selectedCategory luôn hợp lệ
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = categories.first;
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 16,
          right: 16,
          bottom: bottomPadding + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thanh kéo (drag handle)
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // === 1. Ô NHẬP TIỀN "XỊN" ===
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: _isExpense ? Colors.redAccent : Colors.green,
              ),
              decoration: const InputDecoration(
                hintText: '0 đ',
                border: InputBorder.none, // Không có viền
                hintStyle: TextStyle(fontSize: 40, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),

            // === 2. Ô NHẬP TIÊU ĐỀ (Giữ nguyên) ===
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Tiêu đề (Tên giao dịch)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              ),
            ),
            const SizedBox(height: 20),
            
            // === 3. SWITCH (Giữ nguyên) ===
            Row(
              mainAxisAlignment: MainAxisAlignment.center, // Cho ra giữa
              children: [
                const Text('Thu nhập', style: TextStyle(fontSize: 16)),
                Switch.adaptive(
                  value: _isExpense,
                  onChanged: (newValue) {
                    setState(() {
                      _isExpense = newValue;
                      _selectedCategory = (_isExpense ? _expenseCategories : _incomeCategories).first;
                    });
                  },
                  activeColor: Colors.redAccent,
                  inactiveThumbColor: Colors.green,
                ),
                const Text('Chi tiêu', style: TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),

            // === 4. CHỌN DANH MỤC (LỘT XÁC) ===
            const Text(
              'Chọn Danh mục',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 60, // Chiều cao cố định cho danh sách cuộn ngang
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = _selectedCategory == category;
                  final icon = _getIconForCategory(category, _isExpense);

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      avatar: CircleAvatar( // Dùng CircleAvatar
                      backgroundColor: getCategoryColor(category, isExpense: _isExpense).withOpacity(0.1),
                      child: Icon(
                        icon, // 'icon' đã được lấy ở trên
                        color: getCategoryColor(category, isExpense: _isExpense), 
                        size: 18,
                        ),
                        ),
                      label: Text(category),
                      selected: isSelected,
selectedColor: getCategoryColor(category, isExpense: _isExpense),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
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
            // === KẾT THÚC LỘT XÁC ===
            
            const SizedBox(height: 16),

            // === 5. CHỌN NGÀY (Giữ nguyên) ===
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Ngày: ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                TextButton.icon(
                  onPressed: _presentDatePicker,
                  icon: const Icon(Icons.calendar_today, color: Colors.green),
                  label: const Text(
                    'Chọn ngày',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // === 6. NÚT SUBMIT (Giữ nguyên) ===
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
              child: Text(
                _isEditMode ? 'Cập Nhật Giao Dịch' : 'Thêm Giao Dịch',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
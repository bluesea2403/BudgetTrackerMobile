// lib/widgets/filter_modal_sheet.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Callback sẽ trả về 3 giá trị: Ngày BĐ, Ngày KT, Loại (true=Chi, false=Thu, null=Cả hai)
typedef FilterCallback = void Function(
    DateTime? startDate, DateTime? endDate, bool? isExpense);

class FilterModalSheet extends StatefulWidget {
  // Nhận các giá trị lọc hiện tại từ 'MainScreen'
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final bool? initialIsExpense;
  final FilterCallback onApply;

  const FilterModalSheet({
    super.key,
    required this.onApply,
    this.initialStartDate,
    this.initialEndDate,
    this.initialIsExpense,
  });

  @override
  State<FilterModalSheet> createState() => _FilterModalSheetState();
}

class _FilterModalSheetState extends State<FilterModalSheet> {
  // Đây là các biến "tạm" để người dùng chọn
  DateTime? _tempStartDate;
  DateTime? _tempEndDate;
  bool? _tempIsExpense;

  @override
  void initState() {
    super.initState();
    // Copy giá trị hiện tại vào biến "tạm"
    _tempStartDate = widget.initialStartDate;
    _tempEndDate = widget.initialEndDate;
    _tempIsExpense = widget.initialIsExpense;
  }

  // Hàm chọn ngày
  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: (isStart ? _tempStartDate : _tempEndDate) ?? now,
      firstDate: DateTime(2023),
      lastDate: now,
    );

    if (pickedDate != null) {
      setState(() {
        if (isStart) {
          _tempStartDate = pickedDate;
        } else {
          _tempEndDate = pickedDate;
        }
      });
    }
  }

  // Hàm định dạng ngày cho nút
  String _formatDate(DateTime? date) {
    if (date == null) return 'Chọn ngày';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          // 1. Tiêu đề và Thanh kéo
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
          const Text(
            'Bộ lọc Giao Dịch',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // 2. Chọn Ngày (Từ ngày - Đến ngày)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Từ ngày', style: TextStyle(color: Colors.grey)),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(_formatDate(_tempStartDate)),
                      onPressed: () => _pickDate(true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Đến ngày', style: TextStyle(color: Colors.grey)),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(_formatDate(_tempEndDate)),
                      onPressed: () => _pickDate(false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Chọn Loại Giao Dịch
          const Text('Loại giao dịch', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Wrap( // Dùng Wrap để tự xuống dòng nếu không đủ chỗ
            spacing: 8.0,
            children: [
              ChoiceChip(
                label: const Text('Tất cả'),
                selected: _tempIsExpense == null,
                onSelected: (selected) {
                  setState(() => _tempIsExpense = null);
                },
              ),
              ChoiceChip(
                label: const Text('Chi phí'),
                selected: _tempIsExpense == true,
                onSelected: (selected) {
                  setState(() => _tempIsExpense = true);
                },
              ),
              ChoiceChip(
                label: const Text('Thu nhập'),
                selected: _tempIsExpense == false,
                onSelected: (selected) {
                  setState(() => _tempIsExpense = false);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 4. Các nút Hành động
          Row(
            children: [
              // Nút "Xóa lọc"
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Đóng modal và trả về giá trị null (Xóa lọc)
                    Navigator.pop(context);
                    widget.onApply(null, null, null);
                  },
                  child: const Text('Xóa Tất Cả'),
                ),
              ),
              const SizedBox(width: 10),
              // Nút "Áp dụng"
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Đóng modal và trả về các giá trị "tạm"
                    Navigator.pop(context);
                    widget.onApply(_tempStartDate, _tempEndDate, _tempIsExpense);
                  },
                  child: const Text('Áp Dụng'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
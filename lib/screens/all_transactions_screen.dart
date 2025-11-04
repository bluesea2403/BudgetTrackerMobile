// lib/screens/all_transactions_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart'; // Cần để gọi Stream
// Màn hình tất cả giao dịch
// Màn hình này cần nhận hàm Sửa và Xóa từ MainScreen
class AllTransactionsScreen extends StatelessWidget {
  final Function(BuildContext, TransactionModel) onEdit;
  final Function(String) onDelete;

  const AllTransactionsScreen({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tất Cả Giao Dịch'),
      ),
      // Dùng StreamBuilder riêng để lấy TẤT CẢ giao dịch
      body: StreamBuilder<List<TransactionModel>>(
        stream: firestoreService.getTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Không có giao dịch nào.'));
          }

          final allTransactions = snapshot.data!;

          return ListView.builder(
            itemCount: allTransactions.length,
            itemBuilder: (ctx, index) {
              final tx = allTransactions[index];
              // Tái sử dụng hàm _buildTransactionItem
              return _buildTransactionItem(
                context,
                tx,
                () => onDelete(tx.id),
                () => onEdit(context, tx),
              );
            },
          );
        },
      ),
    );
  }

  // === DÁN 3 HÀM HELPER TỪ home_screen.dart VÀO ĐÂY ===

  // 1. HÀM BUILD ITEM (Copy từ HomeScreen)
  Widget _buildTransactionItem(BuildContext context, TransactionModel tx,
      VoidCallback onDelete, VoidCallback onEdit) {
    // (Code Slidable y hệt như HomeScreen)
    final dateFormatted = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
    final color = tx.isExpense ? Colors.redAccent : Colors.green;

    return Slidable(
      key: ValueKey(tx.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => onEdit(),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Sửa',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (ctx) => onDelete(),
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Xóa',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        child: ListTile(
          onTap: onEdit,
          leading: CircleAvatar(
            radius: 30,
            backgroundColor: color.withAlpha(26),
            child: Icon(
              _getIconForCategory(tx.category, tx.isExpense),
              color: color,
              size: 28,
            ),
          ),
          title: Text(
            tx.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            '${tx.category}  •  $dateFormatted',
            style: const TextStyle(color: Colors.grey),
          ),
          trailing: Text(
            '${tx.isExpense ? '-' : '+'} ${_formatCurrency(tx.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  // 2. HÀM HELPER LẤY ICON (Copy từ HomeScreen)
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

  // 3. HÀM HELPER ĐỊNH DẠNG TIỀN (Copy từ HomeScreen)
  String _formatCurrency(double amount) {
    return NumberFormat.compactCurrency(locale: 'vi_VN', symbol: 'đ')
        .format(amount);
  }
}
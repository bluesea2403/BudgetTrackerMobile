// lib/screens/home_screen.dart
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/transaction_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'all_transactions_screen.dart';

// Chuyển thành STATELESSWIDGET (đơn giản hơn)
class HomeScreen extends StatelessWidget {
  // Nhận dữ liệu và hàm từ MainScreen
  final List<TransactionModel> transactions;
  final Function(BuildContext, TransactionModel) onEdit;
  final Function(String) onDelete;

  // Constructor ĐÚNG
  const HomeScreen({
    super.key,
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  // Build mới dùng STACK
  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final appBarHeight = kToolbarHeight;

    // CẤU TRÚC ĐÚNG: DÙNG COLUMN (Không phải Stack)
    return Column(
      children: [
        // === KHỐI 1: HEADER (NỀN + NỘI DUNG) ===
        _buildGradientBackground(
          context,
          Column(
            children: [
              SizedBox(height: statusBarHeight + appBarHeight),
              _buildStatsChart(transactions), //BIỂU ĐỒ
              _buildBalanceSummary(transactions), //SỐ DƯ
            ],
          ),
        ),

        // === KHỐI 2: DANH SÁCH GIAO DỊCH ===
        _buildSectionHeader(context, onEdit, onDelete),
        Expanded(
          child: transactions.isEmpty
              ? Center(
                  child: Text(
                    'Chưa có giao dịch nào.',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8),
                  itemCount: transactions.length,
                  itemBuilder: (ctx, index) {
                    final tx = transactions[index];
                    return _buildTransactionItem(
                        context, tx, () => onDelete(tx.id), () => onEdit(context, tx));
                  },
                ),
        ),
      ],
    );
  }

  // === 2. HELPER: NỀN GRADIENT ===
  Widget _buildGradientBackground(BuildContext context, Widget child) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green[600]!,
            Colors.green[400]!,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: child,
    );
  }

  // === 3. HELPER: BIỂU ĐỒ (UI từ StatsChart, ĐÃ SỬA) ===
  Widget _buildStatsChart(List<TransactionModel> recentTransactions) {
    // (Logic tính toán copy y hệt từ StatsChart)
    final groupedTransactionValues = List.generate(7, (index) {
      final weekDay = DateTime.now().subtract(Duration(days: index));
      double totalSum = 0.0;
      for (var tx in recentTransactions) {
        if (tx.isExpense &&
            tx.date.day == weekDay.day &&
            tx.date.month == weekDay.month &&
            tx.date.year == weekDay.year) {
          totalSum += tx.amount;
        }
      }
      return {
        'day': DateFormat('E').format(weekDay).substring(0, 1),
        'amount': totalSum,
      };
    }).reversed.toList();
    final totalSpending = groupedTransactionValues.fold(0.0, (sum, item) {
    return sum + (item['amount'] as double);
    });

    // (UI cũng copy từ StatsChart, nhưng BỎ CARD và SỬA MÀU CHỮ)
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Chi tiêu 7 ngày qua',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatCurrency(totalSpending), // Gọi hàm helper
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white, // Sửa màu
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: totalSpending == 0 ? 1 : totalSpending * 1.2,
                barTouchData: BarTouchData(enabled: true,
                touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      // Lấy ngày và số tiền của cột
                      final day = groupedTransactionValues[group.x.toInt()]['day'] as String;
                      final amount = rod.toY;
                      
                      return BarTooltipItem(
                        '$day\n', // Hiển thị ngày (S, M, T...)
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        children: <TextSpan>[
                          TextSpan(
                            text: _formatCurrency(amount), // Hiển thị SỐ TIỀN
                            style: TextStyle(
                              color: Colors.yellow[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      // (Copy hàm getBottomTitles vào đây)
                      getTitlesWidget: (double value, TitleMeta meta) {
                        const style = TextStyle(
                          color: Colors.white70, // Sửa màu
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        );
                        String text;
                        switch (value.toInt()) {
                          case 0: text = groupedTransactionValues[0]['day'] as String; break;
                          case 1: text = groupedTransactionValues[1]['day'] as String; break;
                          case 2: text = groupedTransactionValues[2]['day'] as String; break;
                          case 3: text = groupedTransactionValues[3]['day'] as String; break;
                          case 4: text = groupedTransactionValues[4]['day'] as String; break;
                          case 5: text = groupedTransactionValues[5]['day'] as String; break;
                          case 6: text = groupedTransactionValues[6]['day'] as String; break;
                          default: text = ''; break;
                        }
                        return SideTitleWidget(meta: meta, space: 4.0, child: Text(text, style: style));
                      },
                      reservedSize: 38,
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                barGroups: groupedTransactionValues.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value['amount'] as double,
                        color: Colors.white.withAlpha(230), // Sửa màu
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // === 4. HELPER: SỐ DƯ (UI từ BalanceSummary, ĐÃ SỬA) ===
  Widget _buildBalanceSummary(List<TransactionModel> transactions) {
    // (Logic tính toán copy y hệt từ BalanceSummaryCard)
    double totalIncome = 0.0;
    double totalExpense = 0.0;
    for (var tx in transactions) {
      if (tx.isExpense) {
        totalExpense += tx.amount;
      } else {
        totalIncome += tx.amount;
      }
    }
    final double balance = totalIncome - totalExpense;

    // (UI cũng copy từ BalanceSummaryCard, nhưng BỎ CARD và SỬA MÀU CHỮ)
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      // Thêm một đường viền mờ ở trên
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withAlpha(26))),
      ),
      child: Column(
        children: [
          // Dòng Số Dư
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Số Dư Hiện Tại:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white, // Sửa màu
                ),
              ),
              Text(
                _formatCurrency(balance), // Gọi helper
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: balance < 0 ? Colors.orange[300] : Colors.white, // Sửa màu
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Dòng Thu nhập & Chi tiêu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tổng Thu Nhập:', style: TextStyle(fontSize: 16, color: Colors.white)),
              Text(
                _formatCurrency(totalIncome), // Gọi helper
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tổng Chi Tiêu:', style: TextStyle(fontSize: 16, color: Colors.white)),
              Text(
                _formatCurrency(totalExpense), // Gọi helper
                style: TextStyle(fontSize: 16, color: Colors.orange[300]),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // === 5. HELPER: TIÊU ĐỀ "GIAO DỊCH" ===
  Widget _buildSectionHeader(BuildContext context,
  Function(BuildContext, TransactionModel) onEdit, // <-- THÊM DÒNG NÀY
  Function(String) onDelete, // <-- THÊM DÒNG NÀY
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 24.0, bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Giao dịch gần đây',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AllTransactionsScreen(
          onEdit: onEdit,     // Truyền hàm Sửa
          onDelete: onDelete, // Truyền hàm Xóa
        ),
      ),
    );
            },
            child: const Text('Xem tất cả'),
          )
        ],
      ),
    );
  }

  // GIỮ PHẦN NÀY
  Widget _buildTransactionItem(BuildContext context, TransactionModel tx,
      VoidCallback onDelete, VoidCallback onEdit) {
    
    // (Các khai báo biến này giữ nguyên)
    final dateFormatted = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
    final color = tx.isExpense ? Colors.redAccent : Colors.green;

    // BỌC MỌI THỨ BẰNG SLIDABLE
    return Slidable(
      key: ValueKey(tx.id), // Key để Flutter nhận diện item

      // === HÀNH ĐỘNG KHI TRƯỢT SANG TRÁI ===
      endActionPane: ActionPane(
        motion: const ScrollMotion(), // Hiệu ứng trượt
        children: [
          // 1. NÚT SỬA (EDIT)
          SlidableAction(
            onPressed: (ctx) => onEdit(), // Gọi hàm onEdit
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Sửa',
            borderRadius: BorderRadius.circular(12),
          ),
          // 2. NÚT XÓA (DELETE)
          SlidableAction(
            onPressed: (ctx) => onDelete(), // Gọi hàm onDelete
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Xóa',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),

      // === PHẦN GIAO DIỆN (ĐÃ ĐƯỢC DỌN DẸP) ===
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        child: ListTile(
          onTap: onEdit, // Vẫn giữ: nhấn vào giữa là Sửa
          
          // 1. LEADING (BÊN TRÁI): ICON (Giữ nguyên)
          leading: CircleAvatar(
            radius: 30,
            backgroundColor: color.withAlpha(26), 
            child: Icon(
              _getIconForCategory(tx.category, tx.isExpense),
              color: color,
              size: 28,
            ),
          ),
          
          // 2. TITLE: Tên giao dịch (Giữ nguyên)
          title: Text(
            tx.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          // 3. SUBTITLE: Danh mục và Ngày (Giữ nguyên)
          subtitle: Text(
            '${tx.category}  •  $dateFormatted',
            style: const TextStyle(color: Colors.grey),
          ),

          // === DỌN DẸP LỚN NHẤT ===
          // 4. TRAILING: CHỈ CÒN LẠI SỐ TIỀN
          // (Chúng ta đã XÓA nút thùng rác 🗑️ và `Column`)
          trailing: Text(
            '${tx.isExpense ? '-' : '+'} ${_formatCurrency(tx.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: color,
            ),
          ),
          // === KẾT THÚC DỌN DẸP ===
        ),
      ),
    );
  }

  // 2. HÀM HELPER LẤY ICON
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

  // 3. HÀM HELPER ĐỊNH DẠNG TIỀN
  String _formatCurrency(double amount) {
    return NumberFormat.compactCurrency(locale: 'vi_VN', symbol: 'đ')
        .format(amount);
  }
}
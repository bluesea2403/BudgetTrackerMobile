// lib/widgets/stats_chart.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class StatsChart extends StatelessWidget {
  final List<TransactionModel> recentTransactions;

  const StatsChart({super.key, required this.recentTransactions});

  // 1. Dữ liệu nhóm
  List<Map<String, dynamic>> get groupedTransactionValues {
    return List.generate(7, (index) {
      // Lấy 7 ngày ngược lại (hôm nay, hôm qua, ...)
      final weekDay = DateTime.now().subtract(Duration(days: index));
      double totalSum = 0.0;

      // Tính tổng chi tiêu cho ngày đó
      for (var tx in recentTransactions) {
        if (tx.isExpense &&
            tx.date.day == weekDay.day &&
            tx.date.month == weekDay.month &&
            tx.date.year == weekDay.year) {
          totalSum += tx.amount;
        }
      }

      return {
        'day': DateFormat('E').format(weekDay).substring(0, 1), // Tên ngày (T2, T3)
        'amount': totalSum,
      };
    }).reversed.toList(); // Đảo ngược để ngày gần nhất ở cuối
  }

  // 2. Tổng chi tiêu 7 ngày
  double get totalSpending {
    return groupedTransactionValues.fold(0.0, (sum, item) {
      return sum + item['amount'];
    });
  }

  // 3. Hàm tạo kiểu cho các cột
  BarChartGroupData makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: Colors.green,
          width: 20,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }

  // 4. Hàm tạo kiểu cho tiêu đề đáy (T2, T3, T4...)
  Widget getBottomTitles(double value, TitleMeta meta) {
    const style = TextStyle(
      color: Colors.black54,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    );
    String text;
    switch (value.toInt()) {
      case 0:
        text = groupedTransactionValues[0]['day'];
        break;
      case 1:
        text = groupedTransactionValues[1]['day'];
        break;
      case 2:
        text = groupedTransactionValues[2]['day'];
        break;
      case 3:
        text = groupedTransactionValues[3]['day'];
        break;
      case 4:
        text = groupedTransactionValues[4]['day'];
        break;
      case 5:
        text = groupedTransactionValues[5]['day'];
        break;
      case 6:
        text = groupedTransactionValues[6]['day'];
        break;
      default:
        text = '';
        break;
    }
    return SideTitleWidget(
      meta: meta,
      //axisSide: meta.axisSide,
      space: 4.0,
      child: Text(text, style: style),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(10),
color: Theme.of(context).cardTheme.color ?? Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Chi tiêu 7 ngày qua',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              NumberFormat.compactCurrency(locale: 'vi_VN', symbol: 'đ').format(totalSpending),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green[900],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 120,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: totalSpending * 1.2, // Cao hơn tổng 20%
                  barTouchData: BarTouchData(
                    enabled: false,
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: getBottomTitles,
                        reservedSize: 38,
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barGroups: groupedTransactionValues.asMap().entries.map((entry) {
                    int index = entry.key;
                    Map<String, dynamic> data = entry.value;
                    return makeGroupData(index, data['amount']);
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
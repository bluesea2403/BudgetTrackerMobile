// lib/screens/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import 'package:intl/intl.dart'; // Cần để định dạng tiền
import 'package:lottie/lottie.dart';

// Chuyển thành StatefulWidget để quản lý TabController
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

// Thêm "SingleTickerProviderStateMixin" để làm animation cho TabBar
class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final firestoreService = FirestoreService();
  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Khởi tạo TabController với 2 tab
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose(); // Hủy controller khi không dùng
    super.dispose();
  }
  // === 2. HÀM HELPER MỚI (ĐỂ ĐIỀU KHIỂN THÁNG) ===
  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month - 1, // Lùi 1 tháng
        _selectedMonth.day,
      );
    });
  }

  void _goToNextMonth() {
    // Chỉ cho phép "tiến" đến tháng hiện tại
    final now = DateTime.now();
    if (_selectedMonth.year < now.year ||
        (_selectedMonth.year == now.year && _selectedMonth.month < now.month)) {
      setState(() {
        _selectedMonth = DateTime(
          _selectedMonth.year,
          _selectedMonth.month + 1, // Tiến 1 tháng
          _selectedMonth.day,
        );
      });
    }
  }
// === 3. WIDGET MỚI (BỘ CHỌN THÁNG) ===
  Widget _buildMonthSelector() {
    final now = DateTime.now();
    // Kiểm tra xem có được phép "tiến" (nút >) không
    final bool canGoNext =
        _selectedMonth.year < now.year ||
        (_selectedMonth.year == now.year && _selectedMonth.month < now.month);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Nút Lùi ( < )
          IconButton(
            icon: const Icon(Icons.arrow_left_rounded),
            onPressed: _goToPreviousMonth,
          ),
          // Hiển thị (Tháng 10 2025)
          Text(
            DateFormat('MMMM yyyy').format(_selectedMonth), // Dùng 'intl'
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          // Nút Tiến ( > )
          IconButton(
            icon: const Icon(Icons.arrow_right_rounded),
            // Nếu không thể "tiến" nữa, vô hiệu hóa nút
            onPressed: canGoNext ? _goToNextMonth : null,
            color: canGoNext ? Colors.green : Colors.grey[400],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding =
        kToolbarHeight + MediaQuery.of(context).padding.top;

    return Column(
      children: [
        SizedBox(height: topPadding),
        // === 4. THÊM BỘ CHỌN THÁNG VÀO UI ===
        _buildMonthSelector(), // <-- WIDGET MỚI CỦA BẠN
        Container(
          color: Theme.of(context).scaffoldBackgroundColor, // Màu nền
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.green, // Màu chữ của tab được chọn
            unselectedLabelColor: Colors.grey, // Màu chữ tab không được chọn
            indicatorColor: Colors.green, // Màu của vạch chân
            tabs: const [
              Tab(text: 'CHI PHÍ'),
              Tab(text: 'THU NHẬP'),
            ],
          ),
        ),

        // 2. NỘI DUNG CỦA 2 TAB (DÙNG StreamBuilder)
        Expanded(
          // Dùng 1 StreamBuilder duy nhất để lấy TẤT CẢ giao dịch
          child: StreamBuilder<List<TransactionModel>>(
          stream: firestoreService.getTransactions(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyState(message: 'Chưa có dữ liệu nào.');
            }

            final allTransactions = snapshot.data!;

            // Trả về TabBarView
            return TabBarView(
              controller: _tabController,
              children: [
                _buildReportView(
                  allTransactions: allTransactions,
                  isExpense: true,
                  selectedMonth: _selectedMonth, 
                ),

                // === TAB 2: NỘI DUNG "THU NHẬP" ===
                _buildReportView(
                  allTransactions: allTransactions,
                  isExpense: false,
                  selectedMonth: _selectedMonth,
                ),
              ],
            );
          },
        ),
        ),
      ],
    );
  }

  Widget _buildReportView({
    required List<TransactionModel> allTransactions,
    required bool isExpense,
    required DateTime selectedMonth,
  }) {
    // 1. Lọc giao dịch (Theo Chi phí/Thu nhập VÀ Theo Tháng ĐƯỢC CHỌN)
    final filteredTransactions = allTransactions
        .where((tx) =>
            tx.isExpense == isExpense &&
            tx.date.month == selectedMonth.month &&
            tx.date.year == selectedMonth.year)
        .toList();

    if (filteredTransactions.isEmpty) {
      return _buildEmptyState(
          message: isExpense
              ? 'Không có chi tiêu nào trong tháng này.'
              : 'Không có thu nhập nào trong tháng này.');
    }

    // 2. Nhóm dữ liệu (Logic cũ)
    final Map<String, double> groupedData = {};
    for (var tx in filteredTransactions) {
      if (groupedData.containsKey(tx.category)) {
        groupedData[tx.category] = groupedData[tx.category]! + tx.amount;
      } else {
        groupedData[tx.category] = tx.amount;
      }
    }
    final totalAmount = groupedData.values.fold(0.0, (sum, item) => sum + item);

    // 3. Trả về UI (Biểu đồ + Danh sách)
    return Column(
      children: [
        // 3.1. BIỂU ĐỒ TRÒN (PIE CHART)
        Container(
          height: 250,
          padding: const EdgeInsets.all(16),
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 50,
              sections: groupedData.entries.map((entry) {
                final percentage = (entry.value / totalAmount * 100);
                return PieChartSectionData(
                  color: _getColorForCategory(
                      entry.key, isExpense), // Dùng hàm màu mới
                  value: entry.value,
                  title: '${percentage.toStringAsFixed(0)}%',
                  radius: 50,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black, blurRadius: 2)],
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // 3.2. DANH SÁCH CHI TIẾT
        Expanded(
          child: ListView.builder(
            itemCount: groupedData.length,
            itemBuilder: (context, index) {
              final category = groupedData.keys.elementAt(index);
              final amount = groupedData.values.elementAt(index);
              final color = _getColorForCategory(category, isExpense);

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.2),
                    child: Icon(Icons.circle, color: color, size: 16),
                  ),
                  title: Text(category),
                  trailing: Text(
                    '${amount.toStringAsFixed(0)}đ', // (Bỏ Compact cho rõ ràng)
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // === HÀM HELPER MỚI: LẤY MÀU (XỊN HƠN) ===
  Color _getColorForCategory(String category, bool isExpense) {
    // Danh sách màu cho CHI TIÊU (Màu nóng)
    final List<Color> expenseColors = [
      Colors.red[400]!, Colors.orange[400]!, Colors.amber[400]!,
      Colors.pink[300]!, Colors.deepOrange[300]!,
    ];
    // Danh sách màu cho THU NHẬP (Màu lạnh)
    final List<Color> incomeColors = [
      Colors.green[400]!, Colors.blue[400]!, Colors.teal[400]!,
      Colors.indigo[300]!, Colors.lightGreen[400]!,
    ];

    final colors = isExpense ? expenseColors : incomeColors;
    final hash = category.hashCode;
    return colors[hash % colors.length];
  }

  // === HÀM HELPER MỚI: MÀN HÌNH TRỐNG "LOTTIE" ===
  // (Chúng ta copy y hệt code Lottie từ 'budget_screen' sang)
  Widget _buildEmptyState({String message = 'Không có dữ liệu trong kỳ này.'}) {
    // (Hãy import 'package:lottie/lottie.dart'; ở đầu file)
    // (Và đảm bảo file 'piggy_bank.json' của bạn đúng tên)
    /*
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/piggy_bank.json', // <-- ĐỔI TÊN FILE CỦA BẠN
            height: 200,
          ),
          const SizedBox(height: 16),
          Text(
            'Không có dữ liệu',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
    */
    // Tạm thời dùng Text, bạn có thể thay bằng Lottie sau
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
      ),
    );
  }
}
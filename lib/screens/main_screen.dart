// lib/screens/main_screen.dart

import 'package:flutter/material.dart';
import 'home_screen.dart'; // Tab 1: Màn hình chính của chúng ta
import 'settings_screen.dart'; // Tab 3: Màn hình Cài đặt
// Chúng ta sẽ tạo 'reports_screen' ngay sau đây
import 'reports_screen.dart'; 
// Thêm vào đầu file main_screen.dart
import '../services/firestore_service.dart';
import '../models/transaction_model.dart';
import '../widgets/add_transaction_sheet.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Cần cho hàm _addNewTransaction (nếu bạn có)
import 'package:cloud_firestore/cloud_firestore.dart'; // Cần cho StreamBuilder
import '../widgets/add_options_modal.dart';
import 'budget_screen.dart';
import '../widgets/add_budget_sheet.dart';
import '../widgets/filter_modal_sheet.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Tab hiện tại đang được chọn
DateTime? _filterStartDate;
DateTime? _filterEndDate;
bool? _filterIsExpense; // null = Tất cả, true = Chi phí, false = Thu nhập
  @override



  final FirestoreService _firestoreService = FirestoreService();
// 1. HÀM THÊM GIAO DỊCH MỚI
  void _addNewTransaction(String title, double amount, DateTime date,
      bool isExpense, String category) {
    _firestoreService.addTransaction(title, amount, date, isExpense, category);
  }
// 2. HÀM CẬP NHẬT
  void _updateTransaction(String id, String title, double amount, DateTime date,
      bool isExpense, String category) {
    _firestoreService.updateTransaction(
        id, title, amount, date, isExpense, category);
  }
  // 3. HÀM MỞ BOTTOM SHEET (THÊM MỚI)
  // *** LƯU Ý: HÀM NÀY SẼ ĐƯỢC GỌI TỪ 'main_screen.dart' SAU NÀY ***
  void _startAddNewTransaction(BuildContext ctx, {bool isExpense = true}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) {
        return AddTransactionSheet(
          onAddTransaction: _addNewTransaction,
          onUpdateTransaction: _updateTransaction,
          defaultIsExpense: isExpense,
        );
      },
    );
  }
  // 4. HÀM MỞ SHEET (CHỈNH SỬA)
  void _startEditTransaction(BuildContext ctx, TransactionModel transaction) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) {
        return AddTransactionSheet(
          existingTransaction: transaction,
          onAddTransaction: _addNewTransaction,
          onUpdateTransaction: _updateTransaction,
          defaultIsExpense: true,
        );
      },
    );
  }
  // 5. HÀM XÓA GIAO DỊCH
  void _deleteTransaction(String id) {
    _firestoreService.deleteTransaction(id);
  }
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
// Thêm hàm này vào _MainScreenState
void _startAddNewBudget(BuildContext ctx) {
  showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    builder: (ctx) => const AddBudgetSheet(),
  );
}
  // === HÀM MỞ MODAL THÊM MỚI (GIỐNG ẢNH 4) ===
  // === THAY THẾ TOÀN BỘ HÀM NÀY ===
void _showAddOptions(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (ctx) {
      // Trả về cái Modal "xịn"
      return AddOptionsModal(
        // 1. Khi nhấn "Chi phí"
        onAddExpense: () {
          Navigator.pop(ctx); // Đóng modal "xịn"
          // Mở form "cũ", bật sẵn "Chi tiêu"
          _startAddNewTransaction(context, isExpense: true); 
        },
        // 2. Khi nhấn "Thu nhập"
        onAddIncome: () {
          Navigator.pop(ctx); // Đóng modal "xịn"
          // Mở form "cũ", bật sẵn "Thu nhập"
          _startAddNewTransaction(context, isExpense: false);
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      // 1. AppBar chung cho cả 3 tab
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? 'Tổng Quan' : (_selectedIndex == 1 ? 'Báo Cáo' : _selectedIndex == 2 ? 'Ngân Sách' : 'Cài Đặt'),
        ),
        backgroundColor: _selectedIndex == 0 
            ? Colors.transparent 
            : Theme.of(context).appBarTheme.backgroundColor,
        elevation: _selectedIndex == 0 ? 0 : null, // 0 = không có bóng
        // === BẮT ĐẦU THÊM MỚI TẠI ĐÂY ===
        actions: [
          // Dùng 'if' để CHỈ hiển thị các nút này
          // khi đang ở tab "Tổng Quan" (index == 0)
          if (_selectedIndex == 0) ...[
            
            // 1. Nút "Menu" (Bộ lọc - Giống app "xịn")
            IconButton(
              icon: const Icon(Icons.filter_list_outlined),
              onPressed: () {
              // === BẮT ĐẦU SỬA ===
              // Mở Modal "xịn"
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (ctx) {
                  return FilterModalSheet(
                    // 1. Truyền giá trị lọc HIỆN TẠI vào
                    initialStartDate: _filterStartDate,
                    initialEndDate: _filterEndDate,
                    initialIsExpense: _filterIsExpense,

                    // 2. Nhận giá trị MỚI khi nhấn "Áp dụng"
                    onApply: (newStart, newEnd, newIsExpense) {
                      setState(() {
                        // Cập nhật "bộ não"
                        _filterStartDate = newStart;
                        _filterEndDate = newEnd;
                        _filterIsExpense = newIsExpense;
                        // StreamBuilder sẽ tự động chạy lại và lọc theo giá trị mới
                      });
                    },
                  );
                },
              );
              // === KẾT THÚC SỬA ===
            },
          ),

            // 2. Nút "Đăng Xuất" (Đã bị mất)
            
          ],
        ],
        // === KẾT THÚC THÊM MỚI ===
        // Các nút actions cũ (Logout, Settings) giờ sẽ nằm trong tab Cài Đặt
        // Nên ta xóa chúng khỏi AppBar
      ),
      
      // 2. Thân app (tự động đổi theo tab)
      // === BẮT ĐẦU SỬA LỖI ===
      body: IndexedStack( // Dùng IndexedStack để giữ state của các tab
        index: _selectedIndex,
        children: <Widget>[
          
          // Tab 0: TỔNG QUAN (StreamBuilder được TẠO MỚI ở đây)
          StreamBuilder<List<TransactionModel>>(
            stream: _firestoreService.getTransactions(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Đã xảy ra lỗi!'));
              }
              final allTransactions = snapshot.data ?? [];

              // LOGIC LỌC (giống hệt code trong initState cũ)
              final filteredTransactions = allTransactions.where((tx) {
                // 1. Lọc theo Loại (Thu/Chi)
                if (_filterIsExpense != null) {
                  if (tx.isExpense != _filterIsExpense) return false;
                }
                
                // 2. Lọc theo Ngày Bắt Đầu
                if (_filterStartDate != null) {
                  // Nếu ngày giao dịch 'tx.date' TRƯỚC ngày lọc 'startDate' -> Bỏ
                  if (tx.date.isBefore(_filterStartDate!)) return false;
                }
                
                // 3. Lọc theo Ngày Kết Thúc
                if (_filterEndDate != null) {
                  // Thêm 1 ngày vào _filterEndDate để bao gồm cả ngày đó
                  final inclusiveEndDate = _filterEndDate!.add(const Duration(days: 1));
                  if (tx.date.isAfter(inclusiveEndDate)) return false;
                }
                
                // Nếu vượt qua 3 bộ lọc -> Giữ lại
                return true; 
              }).toList();
              // === KẾT THÚC LOGIC LỌC MỚI ===

              // 4. Truyền danh sách ĐÃ LỌC
              return HomeScreen(
                transactions: filteredTransactions, // <--- SỬA Ở ĐÂY
                onEdit: _startEditTransaction,
                onDelete: _deleteTransaction,
              );
            },
          ),
          
          // Tab 1: BÁO CÁO
          const ReportsScreen(),
          
          // Tab 2: NGÂN SÁCH
          const BudgetScreen(),
          
          // Tab 3: CÀI ĐẶT
          const SettingsScreen(),
        ],
      ),
      // === KẾT THÚC SỬA LỖI ===
      
      // 3. Nút Thêm mới (FAB)
      // === THAY THẾ TOÀN BỘ KHỐI NÀY ===
  floatingActionButton: Visibility(
    // Ẩn/Hiện nút dựa trên tab
    visible: _selectedIndex == 0 || _selectedIndex == 2, // Chỉ hiện ở tab Tổng quan (0) và Ngân sách (2)
    child: FloatingActionButton(
      backgroundColor: Colors.green,
      onPressed: () {
        // === LOGIC THÔNG MINH ===
        if (_selectedIndex == 0) {
          // Nếu là tab Tổng quan
          _showAddOptions(context); // Mở modal chọn Chi tiêu/Thu nhập
        } else if (_selectedIndex == 2) {
          // Nếu là tab Ngân sách
          _startAddNewBudget(context); // Mở form Thêm Ngân Sách
        }
      },
      child: const Icon(Icons.add),
    ),
  ),
  // === KẾT THÚC THAY THẾ ===

  floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // 4. Thanh Điều Hướng Dưới (BottomNavigationBar)
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(), // Tạo "vết lõm" cho nút FAB
        notchMargin: 6.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // Tab 1: Trang chủ (HomeScreen)
              Expanded(
                child: MaterialButton(
                  minWidth: 40,
                  onPressed: () => _onItemTapped(0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.home_outlined,
                        color: _selectedIndex == 0 ? Colors.green : Colors.grey,
                      ),
                      Text(
                        'Tổng quan',
                        style: TextStyle(
                          color: _selectedIndex == 0 ? Colors.green : Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Tab 2: Báo cáo
              Expanded(
                child: MaterialButton(
                  minWidth: 40,
                  onPressed: () => _onItemTapped(1),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bar_chart_outlined,
                        color: _selectedIndex == 1 ? Colors.green : Colors.grey,
                      ),
                      Text(
                        'Báo cáo',
                        style: TextStyle(
                          color: _selectedIndex == 1 ? Colors.green : Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 48),
              // Tab 3: Cài đặt (SettingsScreen)
              Expanded(
            child: MaterialButton(
              minWidth: 40,
              onPressed: () => _onItemTapped(2), // <-- NÚT MỚI: NGÂN SÁCH (Index 2)
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pie_chart_outline, // Icon mới
                    color: _selectedIndex == 2 ? Colors.green : Colors.grey,
                  ),
                  Text(
                    'Ngân sách',
                    style: TextStyle(
                      color: _selectedIndex == 2 ? Colors.green : Colors.grey,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
              Expanded(
                child: MaterialButton(
                  minWidth: 40,
                  onPressed: () => _onItemTapped(3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.settings_outlined,
                        color: _selectedIndex == 3 ? Colors.green : Colors.grey,
                      ),
                      Text(
                        'Cài đặt',
                        style: TextStyle(
                          color: _selectedIndex == 3 ? Colors.green : Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
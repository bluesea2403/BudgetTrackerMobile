// lib/screens/category_settings_screen.dart

import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/category_model.dart';
import 'package:provider/provider.dart';
// Thêm, xóa danh mục phông bạt
class CategorySettingsScreen extends StatefulWidget {
  const CategorySettingsScreen({super.key});

  @override
  State<CategorySettingsScreen> createState() => _CategorySettingsScreenState();
}

class _CategorySettingsScreenState extends State<CategorySettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late FirestoreService _firestoreService;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Thêm listener để cập nhật FAB
    _tabController.addListener(() {
      setState(() {}); 
    });
  }
  @override
  void didChangeDependencies() {
  super.didChangeDependencies();
  // Nhận "chìa khóa xịn"
  _firestoreService = Provider.of<FirestoreService>(context);
}

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Hàm hiển thị Dialog "Thêm Danh Mục"
  void _showAddCategoryDialog(bool isExpense) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isExpense ? 'Thêm Danh Mục Chi' : 'Thêm Danh Mục Thu'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Tên danh mục'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              child: const Text('Hủy'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            ElevatedButton(
              child: const Text('Thêm'),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  _firestoreService.addCategory(name, isExpense);
                  Navigator.of(ctx).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Lấy màu chủ đạo từ Theme
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài Đặt Danh Mục'),
        // 1. THANH TAB (CHI PHÍ / THU NHẬP)
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: primaryColor,
          tabs: const [
            Tab(text: 'CHI PHÍ'),
            Tab(text: 'THU NHẬP'),
          ],
        ),
      ),
      // 2. NỘI DUNG 2 TAB
      body: TabBarView(
        controller: _tabController,
        children: [
          // === TAB 1: DANH SÁCH CHI PHÍ ===
          _buildCategoryList(isExpense: true),

          // === TAB 2: DANH SÁCH THU NHẬP ===
          _buildCategoryList(isExpense: false),
        ],
      ),
      // 3. NÚT "THÊM DANH MỤC" (Giống Ảnh 2, 3, 5)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Kiểm tra xem đang ở tab nào
          final bool isExpenseTab = _tabController.index == 0;
          _showAddCategoryDialog(isExpenseTab);
        },
        label: const Text('Thêm Danh Mục'),
        icon: const Icon(Icons.add),
        backgroundColor: primaryColor, // Dùng màu Xanh lá
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // Widget helper để "vẽ" 1 danh sách
  Widget _buildCategoryList({required bool isExpense}) {
    return StreamBuilder<List<CategoryModel>>(
      stream: _firestoreService.getCategories(isExpense),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Chưa có danh mục nào.\nHãy nhấn "+" để thêm.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        final categories = snapshot.data!;

        return ListView.builder(
          // Thêm padding để FAB không che mất item cuối cùng
          padding: const EdgeInsets.only(bottom: 80.0), 
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return ListTile(
              // (Bỏ qua icon kéo thả ☰ và icon đầu 🍓 cho đơn giản)
              leading: Icon(
                isExpense ? Icons.remove_circle_outline : Icons.add_circle_outline,
                color: isExpense ? Colors.redAccent : Colors.green,
              ),
              title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                onPressed: () {
                  // Thêm xác nhận trước khi xóa
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Xác nhận xóa'),
                      content: Text('Bạn có chắc muốn xóa danh mục "${category.name}" không?'),
                      actions: [
                        TextButton(
                          child: const Text('Hủy'),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                        TextButton(
                          child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                          onPressed: () {
                            _firestoreService.deleteCategory(category.id);
                            Navigator.of(ctx).pop();
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

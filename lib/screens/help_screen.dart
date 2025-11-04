import 'package:flutter/material.dart';
// Màn hình cách sử dụng
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cách sử dụng'),
        backgroundColor: Theme.of(context).primaryColor, // Màu xanh lá
        foregroundColor: Colors.white, // Chữ trắng
      ),
      body: ListView(
        children: [
          _buildHelpCard(
            icon: Icons.access_time_filled, // Icon cho chi tiêu
            title: 'Cách thêm chi tiêu',
          ),
          _buildHelpCard(
            icon: Icons.monetization_on_outlined, // Icon cho thu nhập
            title: 'Cách thêm thu nhập',
          ),
          _buildHelpCard(
            icon: Icons.account_balance_wallet_outlined, // Icon cho ngân sách
            title: 'Cách thêm ngân sách hàng tháng',
          ),
          _buildHelpCard(
            icon: Icons.grid_view_outlined, // Icon cho danh mục
            title: 'Cách thêm danh mục tùy chỉnh',
          ),
          _buildHelpCard(
            icon: Icons.person_outline, // Icon cho tài khoản
            title: 'Cách thêm tài khoản',
          ),
        ],
      ),
    );
  }

  // Widget helper để tạo từng Card hướng dẫn
  Widget _buildHelpCard({required IconData icon, required String title}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.green[700], size: 30),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () {
          // (Ở đây, có thể điều hướng đến màn hình chi tiết cho từng mục)
        },
      ),
    );
  }
}

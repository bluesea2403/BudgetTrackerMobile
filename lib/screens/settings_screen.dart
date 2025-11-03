import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budget_tracker/screens/help_screen.dart';
import 'category_settings_screen.dart';
import '../services/firestore_service.dart';
import 'edit_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  // Hàm helper để "dịch" tên ThemeMode
  String _getThemeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Sáng';
      case ThemeMode.dark:
        return 'Tối';
      case ThemeMode.system:
      default:
        return 'Theo Hệ Thống';
    }
  }

  // Hàm helper để "vẽ" tiêu đề (TÀI KHOẢN, CÀI ĐẶT)
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 24.0, right: 16.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color?.withAlpha(153),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = FirebaseAuth.instance.currentUser; // Lấy thông tin user

    return ListView(
      children: [
        // 1. KHỐI TÀI KHOẢN
        _buildSectionTitle(context, 'Tài khoản'),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ListTile(
            leading: const Icon(Icons.account_circle_outlined, size: 30),
            title: const Text('Tài khoản của bạn'),
            subtitle: Text(user?.email ?? 'Chưa đăng nhập'), // Hiển thị email
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const EditProfileScreen()),
              ).then((_) async {
                await FirebaseAuth.instance.currentUser?.reload();
                setState(() {}); 
              });
            },
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ListTile(
            leading: Icon(Icons.logout_outlined, color: Colors.red[400]),
            title: Text(
              'Đăng xuất', // <-- NÚT ĐĂNG XUẤT ĐÃ DỜI VÀO ĐÂY
              style: TextStyle(color: Colors.red[400]),
            ),
          onTap: () {
              // Thêm xác nhận trước khi thoát
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Đăng xuất'),
                  content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
                  actions: [
                    TextButton(
                      child: const Text('Hủy'),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    TextButton(
                      child: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        FirebaseAuth.instance.signOut();
                        Navigator.of(ctx).pop(); // Đóng Dialog
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        // === 2. KHỐI CÀI ĐẶT GIAO DIỆN (DÙNG ExpansionTile) ===
        _buildSectionTitle(context, 'Cài đặt'),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          // Dùng ExpansionTile để "giấu" 3 nút radio
          child: ExpansionTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Giao diện'),
            subtitle: Text('Đã chọn: ${_getThemeModeName(themeProvider.themeMode)}'),
            children: [
              // 3 nút Radio "cũ" giờ nằm gọn gàng bên trong
              RadioListTile<ThemeMode>(
                title: const Text('Giao diện Sáng'),
                secondary: const Icon(Icons.light_mode_outlined),
                value: ThemeMode.light,
                groupValue: themeProvider.themeMode,
                activeColor: Colors.blue,
                onChanged: (newMode) {
                  if (newMode != null) {
                    themeProvider.setThemeMode(newMode);
                  }
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Giao diện Tối'),
                secondary: const Icon(Icons.dark_mode_outlined),
                value: ThemeMode.dark,
                groupValue: themeProvider.themeMode,
                activeColor: Colors.blue,
                onChanged: (newMode) {
                  if (newMode != null) {
                    themeProvider.setThemeMode(newMode);
                  }
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Theo Hệ Thống'),
                secondary: const Icon(Icons.settings_system_daydream_outlined),
                value: ThemeMode.system,
                groupValue: themeProvider.themeMode,
                activeColor: Colors.blue,
                onChanged: (newMode) {
                  if (newMode != null) {
                    themeProvider.setThemeMode(newMode);
                  }
                },
              ),
            ],
          ),
        ),
        
        // === 3. KHỐI PLACEHOLDER ===
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.category_outlined),
                title: const Text('Cài đặt danh mục'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  final firestoreService = Provider.of<FirestoreService>(context, listen: false);

                  // 2. Mở màn hình mới
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (newContext) { 
                        // 3. "Tiêm" (re-provide) "chìa khóa xịn"
                        //    cho màn hình mới (CategorySettingsScreen)
                        return Provider<FirestoreService>.value(
                          value: firestoreService,
                          child: const CategorySettingsScreen(),
                        );
                      },
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.paid_outlined),
                title: const Text('Tiền tệ'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text('Cách sử dụng'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (ctx) => const HelpScreen()),
              );
              },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
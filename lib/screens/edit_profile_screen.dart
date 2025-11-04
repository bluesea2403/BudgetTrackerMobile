import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
// Màn hình sửa hồ sơ

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final User? _user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    // Tự động điền Nickname hiện tại vào ô
    if (_user != null) {
      _nameController.text = _user!.displayName ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Hàm "Lưu"
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return; // Nếu form không hợp lệ, không làm gì
    }
    
    setState(() { _isLoading = true; }); // Bật xoay xoay

    try {
      // 1. Cập nhật Nickname (Tên hiển thị)
      await _user?.updateDisplayName(_nameController.text.trim());
      
      // 2. (Tùy chọn) Cập nhật lại user để đảm bảo
      await _user?.reload();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật hồ sơ thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        // 3. Quay lại màn hình Cài Đặt
        Navigator.of(context).pop(); 
      }
    } on FirebaseAuthException catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err.message ?? 'Đã xảy ra lỗi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; }); // Tắt xoay xoay
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sửa Hồ Sơ'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 1. Ô nhập Nickname
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nickname (Tên hiển thị)',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nickname không được để trống.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // 2. Ô Email (Không cho sửa)
              TextFormField(
                initialValue: _user?.email ?? 'Không tìm thấy email',
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200], // Màu xám (bị vô hiệu hóa)
                ),
                readOnly: true, // Không cho sửa
              ),
              const SizedBox(height: 32),

              // 3. Nút Lưu
              if (_isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Lưu Thay Đổi', style: TextStyle(fontSize: 16)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
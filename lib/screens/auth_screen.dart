// lib/screens/auth_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  String _email = '';
  String _password = '';
  bool _isLoginMode = true; // Chuyển đổi giữa Login và Register
  bool _isLoading = false;

  // Hàm xử lý logic Đăng nhập / Đăng ký
  void _trySubmit() async {
    final isValid = _formKey.currentState!.validate();
    FocusScope.of(context).unfocus(); // Đóng bàn phím

    if (isValid) {
      _formKey.currentState!.save();
      setState(() {
        _isLoading = true;
      });

      try {
        if (_isLoginMode) {
          // Logic Đăng nhập
          await _auth.signInWithEmailAndPassword(
            email: _email.trim(),
            password: _password.trim(),
          );
        } else {
          // Logic Đăng ký
          await _auth.createUserWithEmailAndPassword(
            email: _email.trim(),
            password: _password.trim(),
          );
        }
        // (Nếu thành công, StreamBuilder ở AuthWrapper sẽ tự động chuyển màn hình)

      } on FirebaseAuthException catch (err) {
        String message = 'Đã xảy ra lỗi!';
        if (err.message != null) {
          message = err.message!;
        }

        // Hiển thị lỗi
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      } catch (err) {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Đã xảy ra lỗi không xác định.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }

      if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Email
                    TextFormField(
                      key: const ValueKey('email'),
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return 'Vui lòng nhập một email hợp lệ.';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                      onSaved: (value) {
                        _email = value!;
                      },
                    ),
                    // Password
                    TextFormField(
                      key: const ValueKey('password'),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Mật khẩu phải có ít nhất 6 ký tự.';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(labelText: 'Mật khẩu'),
                      obscureText: true, // Ẩn mật khẩu
                      onSaved: (value) {
                        _password = value!;
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_isLoading) const CircularProgressIndicator(),
                    if (!_isLoading)
                      ElevatedButton(
                        onPressed: _trySubmit,
                        child: Text(_isLoginMode ? 'Đăng nhập' : 'Đăng ký'),
                      ),
                    if (!_isLoading)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isLoginMode = !_isLoginMode; // Chuyển chế độ
                          });
                        },
                        child: Text(_isLoginMode
                            ? 'Tạo tài khoản mới'
                            : 'Tôi đã có tài khoản'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
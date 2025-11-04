// lib/screens/onboarding_screen.dart
// Màn hình giới thiệu các slide chào mừng chỉ hiện 1 lần khi cài app
import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_wrapper.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  // Key để lưu vào bộ nhớ
  static const String _onboardingKey = 'has_seen_onboarding';

  // Hàm được gọi khi người dùng nhấn "Xong" hoặc "Bỏ qua"
  void _onIntroEnd(BuildContext context) async {
    // 1. Lưu lại là người dùng đã xem
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);

    // 2. Chuyển đến màn hình AuthWrapper
    // pushReplacement sẽ thay thế màn hình hiện tại
    // (để người dùng không thể nhấn "Back" quay lại onboarding)
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Đây là nơi thiết kế các slide
    final pageDecoration = PageDecoration(
      titleTextStyle:
          const TextStyle(fontSize: 28.0, fontWeight: FontWeight.w700),
      bodyTextStyle: const TextStyle(fontSize: 19.0),
      bodyPadding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
      pageColor: Theme.of(context).scaffoldBackgroundColor,
      imagePadding: EdgeInsets.zero,
    );

    return IntroductionScreen(
      globalBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
      pages: [
        // Slide 1: Chào mừng
        PageViewModel(
          title: "Chào mừng đến với Budget Tracker",
          body:
              "Ứng dụng quản lý chi tiêu cá nhân đơn giản, thông minh và an toàn.",
          image: const Center(child: Icon(Icons.wallet_outlined, size: 100)),
          decoration: pageDecoration,
        ),
        // Slide 2: Tính năng
        PageViewModel(
          title: "Ghi chép giao dịch",
          body:
              "Thêm, sửa, xóa các khoản thu nhập và chi tiêu của bạn một cách nhanh chóng.",
          image:
              const Center(child: Icon(Icons.edit_calendar_outlined, size: 100)),
          decoration: pageDecoration,
        ),
        // Slide 3: Thống kê
        PageViewModel(
          title: "Xem biểu đồ trực quan",
          body:
              "Theo dõi số dư và xem biểu đồ chi tiêu 7 ngày qua để hiểu rõ tài chính của bạn.",
          image: const Center(child: Icon(Icons.bar_chart_outlined, size: 100)),
          decoration: pageDecoration,
        ),
        // Slide 4: Bảo mật
        PageViewModel(
          title: "An toàn & Riêng tư",
          body:
              "Dữ liệu của bạn được lưu trữ an toàn trên đám mây và chỉ một mình bạn có thể xem.",
          image: const Center(child: Icon(Icons.cloud_sync_outlined, size: 100)),
          decoration: pageDecoration,
        ),
      ],
      onDone: () => _onIntroEnd(context), // Nút khi đi hết slide
      onSkip: () => _onIntroEnd(context), // Nút nếu muốn bỏ qua
      showSkipButton: true,
      skip: const Text('Bỏ qua',
          style: TextStyle(fontWeight: FontWeight.w600)),
      next: const Icon(Icons.arrow_forward),
      done: const Text('Bắt đầu',
          style: TextStyle(fontWeight: FontWeight.w600)),
      dotsDecorator: const DotsDecorator(
        size: Size(10.0, 10.0),
        color: Color(0xFFBDBDBD),
        activeSize: Size(22.0, 10.0),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(25.0)),
        ),
      ),
    );
  }
}
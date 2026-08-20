import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'staff@hotel.com');
  final _passwordController = TextEditingController(text: '123456');
  bool _isLoading = false;

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ Email và Mật khẩu!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Gọi API Backend Node.js thực tế
    final result = await AuthService.login(email, password);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      final user = result['data']['user'];
      final role = user['role'] ?? 'CUSTOMER';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đăng nhập thành công! Chào ${user['fullName']} ($role)'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      // Phân luồng màn hình theo Role thực tế nhận từ MongoDB:
      switch (role) {
        case 'ADMIN':
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/admin/dashboard',
            (route) => false,
          );
          break;
        case 'STAFF':
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/staff/dashboard',
            (route) => false,
          );
          break;
        case 'CUSTOMER':
        default:
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/customer/home',
            (route) => false,
          );
          break;
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Đăng nhập thất bại!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập Hệ thống')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chào mừng trở lại!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Đăng nhập dành cho Khách hàng, Lễ tân & Quản lý',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Đăng nhập', style: TextStyle(fontSize: 16)),
                ),
              ),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Chưa có tài khoản?'),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    child: const Text('Đăng ký ngay'),
                  ),
                ],
              ),

              const Divider(height: 40),

              // Bảng tài khoản mẫu (Sample Data) để test 3 vai trò
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tài khoản demo (Bấm để chọn nhanh):',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildDemoAccountTile(
                      role: 'Staff (Lễ tân):',
                      email: 'staff@hotel.com',
                      color: Colors.orange.shade800,
                    ),
                    const SizedBox(height: 6),
                    _buildDemoAccountTile(
                      role: 'Customer (Khách):',
                      email: 'customer@gmail.com',
                      color: Colors.green.shade800,
                    ),
                    const SizedBox(height: 6),
                    _buildDemoAccountTile(
                      role: 'Admin (Quản lý):',
                      email: 'admin@hotel.com',
                      color: Colors.blue.shade800,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDemoAccountTile({
    required String role,
    required String email,
    required Color color,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _emailController.text = email;
          _passwordController.text = '123456';
        });
      },
      child: Row(
        children: [
          Icon(Icons.touch_app, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            '$role ',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color),
          ),
          Text(
            '$email / 123456',
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
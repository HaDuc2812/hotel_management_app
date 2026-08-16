import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'admin@hotel.com');
  final _passwordController = TextEditingController(text: '123456');
  bool _isLoading = false;

  void _handleLogin() async {
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // TODO: BACKEND - Call API: POST /api/v1/auth/login
    // Payload: { "Email": email, "Password": password }
    // Response kỳ vọng: { "token": "...", "roleId": 1 }

    await Future.delayed(const Duration(milliseconds: 500)); // Demo delay
    setState(() => _isLoading = false);

    if (!mounted) return;

    // Phân quyền dựa trên tài khoản mẫu (Sample Data)
    if (email == 'admin@hotel.com' && password == '123456') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/admin/dashboard',
        (route) => false,
      );
    } else if (email == 'customer@gmail.com' && password == '123456') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/customer/rooms',
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email hoặc mật khẩu không đúng! (Dùng tài khoản mẫu bên dưới)',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập')),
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
                'Đăng nhập để quản lý hoặc đặt phòng',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Đăng nhập'),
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

              // Bảng tài khoản mẫu (Sample Data) để test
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
                      'Tài khoản demo:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () {
                        _emailController.text = 'admin@hotel.com';
                        _passwordController.text = '123456';
                      },
                      child: const Text(
                        ' Admin: admin@hotel.com / 123456',
                        style: TextStyle(color: Colors.blue, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () {
                        _emailController.text = 'customer@gmail.com';
                        _passwordController.text = '123456';
                      },
                      child: const Text(
                        ' Customer: customer@gmail.com / 123456',
                        style: TextStyle(color: Colors.blue, fontSize: 12),
                      ),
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
}

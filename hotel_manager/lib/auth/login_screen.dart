import 'package:flutter/material.dart';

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
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    /*
    ===========================================================================
    TODO: BACKEND INTEGRATION (API CALL & JWT STORAGE)
    ===========================================================================
    
    1. Call API Auth Login:
       final response = await http.post(
         Uri.parse('https://api.yourhotel.com/api/v1/auth/login'),
         headers: {'Content-Type': 'application/json'},
         body: jsonEncode({
           'email': email,
           'password': password,
         }),
       );

    2. Response Format Expected:
       {
         "statusCode": 200,
         "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
         "user": {
           "id": 10,
           "email": "staff@hotel.com",
           "fullName": "Nguyen Van A",
           "role": "STAFF" // Options: "ADMIN", "STAFF", "CUSTOMER"
         }
       }

    3. Save Token & Role using Flutter Secure Storage / Shared Preferences:
       final storage = const FlutterSecureStorage();
       await storage.write(key: 'jwt_token', value: responseData['token']);
       await storage.write(key: 'user_role', value: responseData['user']['role']);

    4. Route dynamic based on user.role received from Backend:
       switch (responseData['user']['role']) {
         case 'ADMIN':
           Navigator.pushNamedAndRemoveUntil(context, '/admin/dashboard', (route) => false);
           break;
         case 'STAFF':
           Navigator.pushNamedAndRemoveUntil(context, '/staff/room-matrix', (route) => false);
           break;
         case 'CUSTOMER':
           Navigator.pushNamedAndRemoveUntil(context, '/customer/rooms', (route) => false);
           break;
       }
    ===========================================================================
    */

    // Demo Delay để giả lập gọi API
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _isLoading = false);

    if (!mounted) return;

    // Giả lập phân quyền cứng (Hardcoded Mock Data cho Demo)
    if (email == 'admin@hotel.com' && password == '123456') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/admin/dashboard',
        (route) => false,
      );
    } else if (email == 'staff@hotel.com' && password == '123456') {
      // Route chính dành cho Staff: Sơ đồ phòng 5 tầng & Quản lý Walk-in
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/staff/dashboard',
        (route) => false,
      );
    } else if (email == 'customer@gmail.com' && password == '123456') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/customer/home',
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email hoặc mật khẩu không đúng! (Chọn tài khoản demo bên dưới)',
          ),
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
import 'package:flutter/material.dart';

class AdminAccountDetailScreen extends StatefulWidget {
  const AdminAccountDetailScreen({super.key});

  @override
  State<AdminAccountDetailScreen> createState() =>
      _AdminAccountDetailScreenState();
}

class _AdminAccountDetailScreenState extends State<AdminAccountDetailScreen> {
  Map<String, dynamic>? _user;
  bool _isLoading = true;
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _user = args;
        _fetchUserDetails(_user!['UserID']);
      } else {
        setState(() => _isLoading = false);
      }
      _isInit = false;
    }
  }

  void _fetchUserDetails(dynamic userId) async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/admin/users/$userId
    // Expected response format:
    // {
    //   "UserID": 1,
    //   "FullName": "Nguyễn Văn A",
    //   "Email": "nguyenvana@gmail.com",
    //   "Phone": "0987654321",
    //   "Role": "Customer", // "Admin" | "Customer" | "Staff"
    //   "Status": "Active", // "Active" | "Blocked"
    //   "CreatedAt": "2026-01-15"
    // }

    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null && !_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết tài khoản')),
        body: const Center(child: Text('Không tìm thấy thông tin tài khoản.')),
      );
    }

    final isActive = _user?['Status'] == 'Active';

    return Scaffold(
      appBar: AppBar(
        title: Text('Tài khoản #${_user?['UserID'] ?? ''}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Chỉnh sửa tài khoản',
            onPressed: () async {
              // Chuyển sang màn hình Cập nhật tài khoản
              final isUpdated = await Navigator.pushNamed(
                context,
                '/admin/users/update',
                arguments: _user, // Truyền Data dạng Map
              );

              if (isUpdated == true) {
                _fetchUserDetails(_user!['UserID']);
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.blue.shade100,
                      child: Text(
                        (_user?['FullName'] ?? 'U')[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _user?['FullName'] ?? '',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Chip(
                    label: Text(_user?['Role'] ?? 'Customer'),
                    backgroundColor: Colors.blue.shade50,
                  ),
                  const SizedBox(height: 20),

                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('Email'),
                          subtitle: Text(_user?['Email'] ?? 'N/A'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('Số điện thoại'),
                          subtitle: Text(_user?['Phone'] ?? 'N/A'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.shield_outlined),
                          title: const Text('Trạng thái tài khoản'),
                          subtitle: Text(
                            isActive ? 'Hoạt động' : 'Đã bị khóa',
                            style: TextStyle(
                              color: isActive ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.calendar_today_outlined),
                          title: const Text('Ngày tham gia'),
                          subtitle: Text(_user?['CreatedAt'] ?? 'N/A'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

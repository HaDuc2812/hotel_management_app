import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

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
        _fetchUserDetails(_user!['_id'] ?? _user!['UserID']);
      } else {
        setState(() => _isLoading = false);
      }
      _isInit = false;
    }
  }

  void _fetchUserDetails(dynamic userId) async {
    if (userId == null) return;
    setState(() => _isLoading = true);

    final result = await AdminService.getUserById(userId.toString());

    if (!mounted) return;

    if (result['success'] == true) {
      final item = result['data'];
      final role = item['roleId'];
      final createdAtStr = item['createdAt'] != null ? item['createdAt'].toString().split('T')[0] : '';

      setState(() {
        _user = {
          "_id": item['_id'],
          "UserID": item['_id'],
          "FullName": item['fullName'] ?? '',
          "Email": item['email'] ?? '',
          "Phone": item['phone'] ?? '',
          "Address": item['address'] ?? '',
          "AvatarUrl": item['avatarUrl'] ?? '',
          "Role": role is Map ? (role['roleName'] ?? 'CUSTOMER') : 'CUSTOMER',
          "Status": "Active",
          "CreatedAt": createdAtStr,
        };
      });
    }

    setState(() => _isLoading = false);
  }

  void _deleteUser() async {
    if (_user == null) return;
    final userId = _user!['_id'] ?? _user!['UserID'];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa tài khoản'),
        content: Text('Bạn có chắc chắn muốn xóa tài khoản ${_user!['Email']} không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await AdminService.deleteUser(userId.toString());

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Đã xóa tài khoản!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Không thể xóa tài khoản!'), backgroundColor: Colors.red),
      );
    }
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
        title: Text('Tài khoản #${_user?['FullName'] ?? ''}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Chỉnh sửa tài khoản',
            onPressed: () async {
              final isUpdated = await Navigator.pushNamed(
                context,
                '/admin/users/update',
                arguments: _user,
              );

              if (isUpdated == true) {
                _fetchUserDetails(_user!['_id'] ?? _user!['UserID']);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            tooltip: 'Xóa tài khoản',
            onPressed: _deleteUser,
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
                    label: Text(_user?['Role'] ?? 'CUSTOMER'),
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
                          subtitle: Text(_user?['Phone'] ?? 'Chưa cập nhật'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.home_outlined),
                          title: const Text('Địa chỉ'),
                          subtitle: Text(_user?['Address'] ?? 'Chưa cập nhật'),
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

import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';


class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  void _fetchUsers() async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/admin/users
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _users = [
        {
          "UserID": 1,
          "FullName": "Nguyễn Văn Admin",
          "Email": "admin@hotel.com",
          "Phone": "0912345678",
          "Role": "Admin",
          "Status": "Active",
          "CreatedAt": "2026-01-01",
        },
        {
          "UserID": 2,
          "FullName": "Trần Thị Khách",
          "Email": "customer@gmail.com",
          "Phone": "0987654321",
          "Role": "Customer",
          "Status": "Active",
          "CreatedAt": "2026-02-10",
        },
        {
          "UserID": 3,
          "FullName": "Lê Văn Bị Khóa",
          "Email": "blocked@gmail.com",
          "Phone": "0900000000",
          "Role": "Customer",
          "Status": "Blocked",
          "CreatedAt": "2026-03-05",
        },
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý người dùng')),
      drawer: const AdminDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _fetchUsers(),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _users.length,
                itemBuilder: (context, index) {
                  final user = _users[index];
                  final isActive = user['Status'] == 'Active';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Text(
                          (user['FullName'] ?? 'U')[0].toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        user['FullName'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('${user['Email']} • ${user['Role']}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isActive ? 'Hoạt động' : 'Đã khóa',
                              style: TextStyle(
                                color: isActive
                                    ? Colors.green.shade900
                                    : Colors.red.shade900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      // Điều hướng sang trang Account Detail khi nhấn vào bất kỳ entry nào
                      onTap: () async {
                        final isUpdated = await Navigator.pushNamed(
                          context,
                          '/admin/users/detail',
                          arguments:
                              user, // Truyền Map data của user sang trang detail
                        );

                        // Reload lại danh sách nếu có sự thay đổi từ trang detail/update
                        if (isUpdated == true) {
                          _fetchUsers();
                        }
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}

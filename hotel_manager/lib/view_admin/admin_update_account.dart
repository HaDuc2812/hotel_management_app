import 'package:flutter/material.dart';

class AdminUpdateAccountScreen extends StatefulWidget {
  const AdminUpdateAccountScreen({super.key});

  @override
  State<AdminUpdateAccountScreen> createState() =>
      _AdminUpdateAccountScreenState();
}

class _AdminUpdateAccountScreenState extends State<AdminUpdateAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  int? _userId;
  String _role = 'Customer';
  String _status = 'Active';

  bool _isInit = true;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final user =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      if (user != null) {
        _userId = user['UserID'];
        _fullNameCtrl.text = user['FullName'] ?? '';
        _phoneCtrl.text = user['Phone'] ?? '';
        _role = user['Role'] ?? 'Customer';
        _status = user['Status'] ?? 'Active';
      }
      _isInit = false;
    }
  }

  void _submitUpdateAccount() async {
    if (_formKey.currentState!.validate() && _userId != null) {
      setState(() => _isSubmitting = true);

      final payload = {
        "FullName": _fullNameCtrl.text.trim(),
        "Phone": _phoneCtrl.text.trim(),
        "Role": _role,
        "Status": _status,
      };

      // TODO: BACKEND - Call API: PUT /api/v1/admin/users/$_userId
      // Payload: payload

      await Future.delayed(const Duration(milliseconds: 500));
      setState(() => _isSubmitting = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật tài khoản thành công!')),
        );
        Navigator.pop(
          context,
          true,
        ); // Trả về true để làm mới trang Detail/List
      }
    }
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cập nhật tài khoản'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _fullNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Vui lòng nhập họ tên'
                    : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Vui lòng nhập số điện thoại'
                    : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(
                  labelText: 'Vai trò (Role)',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Customer',
                    child: Text('Customer (Khách hàng)'),
                  ),
                  DropdownMenuItem(
                    value: 'Staff',
                    child: Text('Staff (Nhân viên)'),
                  ),
                  DropdownMenuItem(
                    value: 'Admin',
                    child: Text('Admin (Quản trị viên)'),
                  ),
                ],
                onChanged: (val) => setState(() => _role = val!),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Trạng thái tài khoản',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Active',
                    child: Text('Active (Đang hoạt động)'),
                  ),
                  DropdownMenuItem(
                    value: 'Blocked',
                    child: Text('Blocked (Đã bị khóa)'),
                  ),
                ],
                onChanged: (val) => setState(() => _status = val!),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitUpdateAccount,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Lưu thay đổi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/models/user_model.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_dropdown_menu_item.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';

class FormUserScreen extends StatefulWidget {
  final UserModel? user;
  const FormUserScreen({super.key, this.user});

  @override
  State<FormUserScreen> createState() => _FormUserScreenState();
}

class _FormUserScreenState extends State<FormUserScreen> {
  final Map<String, String> errors = {};

  final List<Map<String, String>> _roleOptions = const [
    {'value': 'owner', 'label': 'Owner'},
    {'value': 'kasir', 'label': 'Kasir'},
  ];

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedRole;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool get _isEdit => widget.user != null;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    if (user != null) {
      _nameController.text = user.name;
      _usernameController.text = user.username;
      _emailController.text = user.email;
      _phoneController.text = user.phone;
      _selectedRole = user.role.toLowerCase();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _getError(String field) => errors[field];

  void _clearErrors(String field) {
    if (errors.containsKey(field)) {
      setState(() {
        errors.remove(field);
      });
      _formKey.currentState?.validate();
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() {
      errors.clear();
    });

    if (_nameController.text.trim().isEmpty) {
      errors['name'] = 'Nama pengguna wajib diisi';
    }
    if (_usernameController.text.trim().isEmpty) {
      errors['username'] = 'Username pengguna wajib diisi';
    }
    if (_emailController.text.trim().isEmpty) {
      errors['email'] = 'Email pengguna wajib diisi';
    }
    if (!_isEdit && _passwordController.text.isEmpty) {
      errors['password'] = 'Password pengguna wajib diisi';
    }
    if (_phoneController.text.trim().isEmpty) {
      errors['phone'] = 'Nomor telepon wajib diisi';
    }
    if (_selectedRole == null || _selectedRole!.isEmpty) {
      errors['role'] = 'Peran pengguna wajib dipilih';
    }

    if (errors.isNotEmpty) {
      setState(() {});
      _formKey.currentState?.validate();
      CustomSnackbar.danger(
        context,
        'Gagal menyimpan data, periksa kembali data yang dimasukkan',
      );
      return;
    }

    // shortcut: belum terhubung backend, hanya simulasi simpan
    final user = widget.user;
    if (user != null) {
      user.name = _nameController.text.trim();
      user.username = _usernameController.text.trim();
      user.email = _emailController.text.trim();
      user.phone = _phoneController.text.trim();
      user.role = _selectedRole!;
    }

    CustomSnackbar.success(context, 'Data pengguna berhasil disimpan');
    Navigator.pop(context, true);
  }

  void _cancel() {
    setState(() {
      errors.clear();
    });
    Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manajemen pengguna',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppTheme.placeholderColor,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _nameController,
            label: 'Nama pengguna',
            isRequired: true,
            hintText: 'Nama pengguna',
            onChanged: (_) => _clearErrors('name'),
            validator: (_) => _getError('name'),
            keyboardType: TextInputType.name,
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _usernameController,
            label: 'Username pengguna',
            isRequired: true,
            hintText: 'Username pengguna',
            onChanged: (_) => _clearErrors('username'),
            validator: (_) => _getError('username'),
            keyboardType: TextInputType.text,
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _emailController,
            label: 'Email pengguna',
            isRequired: true,
            hintText: 'Email pengguna',
            onChanged: (_) => _clearErrors('email'),
            validator: (_) => _getError('email'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _passwordController,
            label: 'Password pengguna',
            isRequired: !_isEdit,
            hintText: _isEdit
                ? 'Kosongkan jika tidak diubah'
                : 'Password pengguna',
            onChanged: (_) => _clearErrors('password'),
            validator: (_) => _getError('password'),
            keyboardType: TextInputType.visiblePassword,
            obscureText: true,
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _phoneController,
            label: 'Nomor telepon',
            isRequired: true,
            hintText: 'Nomor telepon',
            onChanged: (_) => _clearErrors('phone'),
            validator: (_) => _getError('phone'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 20),
          CustomDropdownMenuItem(
            items: _roleOptions,
            label: 'Peran pengguna',
            hintText: 'Pilih peran',
            isRequired: true,
            selectedValue: _selectedRole,
            validator: (_) => _getError('role'),
            onChanged: (value) {
              setState(() {
                _selectedRole = value;
              });
              _clearErrors('role');
            },
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 5,
                child: CustomFilledButton(
                  label: 'Simpan pengguna',
                  onPressed: _submit,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: CustomFilledButton(
                  label: 'Batalkan',
                  type: ButtonType.bordered,
                  onPressed: _cancel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

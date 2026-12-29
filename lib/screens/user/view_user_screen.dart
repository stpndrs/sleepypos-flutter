import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/models/user_model.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/widgets/user_card_item.dart';

class ViewUserScreen extends StatefulWidget {
  const ViewUserScreen({super.key});

  @override
  State<ViewUserScreen> createState() => _ViewUserScreenState();
}

class _ViewUserScreenState extends State<ViewUserScreen> {
  final _searchController = TextEditingController();
  bool _isLoading = false;

  // shortcut: data mock lokal, ganti dengan panggilan UserController saat backend siap
  final List<UserModel> _users = [
    UserModel(
      id: '1',
      name: 'Bambang Pamungkas',
      username: 'bambang_pm',
      email: 'bambang@gmail.com',
      phone: '082222222222',
      role: 'owner',
      isActive: true,
    ),
    UserModel(
      id: '2',
      name: 'Aji Santoso',
      username: 'ajisan',
      email: 'ajisan@gmail.com',
      phone: '082222222221',
      role: 'kasir',
      isActive: true,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> get _filteredUsers {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _users;
    return _users.where((u) {
      return u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.username.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  void _toggleStatus(UserModel user) {
    setState(() {
      user.isActive = !user.isActive;
    });
    CustomSnackbar.success(
      context,
      user.isActive
          ? 'Pengguna berhasil diaktifkan'
          : 'Pengguna berhasil dinonaktifkan',
    );
  }

  @override
  Widget build(BuildContext context) {
    final users = _filteredUsers;

    return Scrollbar(
      thickness: 2,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              spacing: 20.0,
              children: <Widget>[
                CustomTextField(
                  controller: _searchController,
                  label: 'Cari pengguna',
                  hintText: 'Nama atau email pengguna',
                  keyboardType: TextInputType.text,
                  onChanged: (_) => setState(() {}),
                ),
                CustomFilledButton(
                  label: 'Tambah pengguna baru',
                  btnWidth: 'full',
                  onPressed: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/users/create',
                    );
                    if (result == true && mounted) {
                      setState(() {});
                    }
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar pengguna',
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${users.length} pengguna',
                      style: TextStyle(
                        color: AppTheme.placeholderColor,
                        fontFamily: 'Sora',
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(),
                  )
                else if (users.isEmpty)
                  const EmptyDataCard(message: 'Data pengguna tidak tersedia')
                else
                  Column(
                    spacing: 12.0,
                    children: users.map((user) {
                      return UserCardItem(
                        user: user,
                        onEdit: () async {
                          final result = await Navigator.pushNamed(
                            context,
                            '/users/edit',
                            arguments: user,
                          );
                          if (result == true && mounted) {
                            setState(() {});
                          }
                        },
                        onToggleStatus: () => _toggleStatus(user),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

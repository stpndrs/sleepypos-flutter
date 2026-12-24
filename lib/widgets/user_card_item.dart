import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/models/user_model.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';

class UserCardItem extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleStatus;

  const UserCardItem({
    super.key,
    required this.user,
    this.onEdit,
    this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isOwner = user.role.toLowerCase() == 'owner';
    final badgeBg = isOwner
        ? const Color(0xFFFFF7CC)
        : const Color(0xFFFFF0E6);
    final badgeFg = isOwner
        ? const Color(0xFF8A6A00)
        : const Color(0xFFA43D00);
    final badgeBorder = isOwner
        ? const Color(0xFFF2E28A)
        : const Color(0xFFFFD4BA);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
        side: const BorderSide(width: .8, color: Color(0xFFE8E4E0)),
      ),
      color: const Color(0xFFFFFFFF),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    user.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.blackColor,
                      fontFamily: 'Onest',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(500.0),
                    border: Border.all(color: badgeBorder, width: 1),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 6.0,
                  ),
                  child: Text(
                    isOwner ? 'Owner' : 'Kasir',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: badgeFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '@${user.username}',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.placeholderColor,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.placeholderColor,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.phone,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.placeholderColor,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 16),
            const Divider(thickness: 1, color: Color(0xFFE8E4E0)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomFilledButton(
                  label: 'Edit pengguna',
                  onPressed: onEdit ?? () {
                    CustomSnackbar.info(context, 'Fitur belum tersedia');
                  },
                ),
                CustomFilledButton(
                  label: user.isActive ? 'Nonaktifkan' : 'Aktifkan',
                  type: ButtonType.bordered,
                  onPressed: onToggleStatus ?? () {
                    CustomSnackbar.info(context, 'Fitur belum tersedia');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

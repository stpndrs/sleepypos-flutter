import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';

enum ButtonType { filled, bordered }

enum ButtonColor { primary, danger, success, info }

class CustomFilledButton extends StatelessWidget {
  final String label;
  final ButtonType type;
  final ButtonColor color;
  final String? btnWidth;
  final VoidCallback? onPressed;

  const CustomFilledButton({
    super.key,
    required this.label,
    this.type = ButtonType.filled,
    this.color = ButtonColor.primary,
    this.btnWidth,
    required this.onPressed,
  });

  Color _getColor() {
    switch (color) {
      case ButtonColor.danger:
        return AppTheme.dangerColor;
      case ButtonColor.success:
        return AppTheme.successColor;
      case ButtonColor.info:
        return AppTheme.infoColor;
      case ButtonColor.primary:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFullWidth = btnWidth == 'full';
    final bool isFilled = type == ButtonType.filled;
    final Color activeColor = _getColor();

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: isFilled ? activeColor : Colors.white,
        foregroundColor: isFilled ? Colors.white : activeColor,
        side: isFilled
            ? BorderSide.none
            : BorderSide(color: activeColor, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: Size(isFullWidth ? double.infinity : 0, 45),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';

enum ButtonType { filled, bordered }

class CustomFilledButton extends StatefulWidget {
  final String label;
  final ButtonType type;
  final String? btnWidth;
  final VoidCallback? onPressed;

  const CustomFilledButton({
    super.key,
    required this.label,
    this.type = ButtonType.filled,
    this.btnWidth,
    required this.onPressed,
  });

  @override
  State<CustomFilledButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomFilledButton> {
  @override
  Widget build(BuildContext context) {
    final bool isFullWidth = widget.btnWidth == 'full';
    final bool isFilled = widget.type == ButtonType.filled;
    return FilledButton(
      onPressed: widget.onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: isFilled ? AppTheme.primaryColor : Colors.white,
        foregroundColor: isFilled ? Colors.white : AppTheme.primaryColor,
        side: isFilled
            ? BorderSide.none
            : BorderSide(color: AppTheme.primaryColor, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: Size(isFullWidth ? double.infinity : 0, 45),
      ),
      child: Text(
        widget.label,
        style: const TextStyle(
          fontSize: 14,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

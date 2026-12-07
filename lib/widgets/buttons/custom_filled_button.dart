import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';

enum ButtonType {
  filled,
  bordered
}

class CustomFilledButton extends StatefulWidget {
  final String label;
  final ButtonType type;
  final VoidCallback? onPressed;

  const CustomFilledButton({
    super.key,
    required this.label,
    this.type = ButtonType.filled,
    required this.onPressed
  });

  @override
  State<CustomFilledButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomFilledButton> {
  @override
  Widget build(BuildContext context) {
    return FilledButton(
        onPressed: widget.onPressed,
        child: Text(
          widget.label,
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Poppins'
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)
          )
        ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isRequired;
  final bool isReadonly;
  final bool obscureText;
  final String? hintText;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final VoidCallback? onTap;
  final int? minLines;
  final int? maxLines;
  final Widget? suffixIcon;
  final TextInputType keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.isRequired = false,
    this.isReadonly = false,
    this.obscureText = false,
    this.hintText,
    this.onChanged,
    this.onTap,
    this.validator,
    this.minLines,
    this.maxLines,
    this.suffixIcon,
    required this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return FormField(
      validator: validator,
      initialValue: controller.text,
      builder: (FormFieldState<String> field) {
        final bool hasErr = field.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                text: label,
                style: TextStyle(
                  color: hasErr ? AppTheme.dangerColor : AppTheme.blackColor,
                  fontFamily: 'Onest',
                  fontWeight: FontWeight.w500,
                ),
                // style:
                children: [
                  if (isRequired)
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: AppTheme.dangerColor,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Onest',
                      ),
                    ),
                ],
              ),
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: controller,
              style: TextStyle(color: AppTheme.blackColor),
              cursorColor: AppTheme.blackColor,
              cursorWidth: 1,
              decoration: InputDecoration(
                hintText: hintText,
                suffixIcon: suffixIcon,
              ),
              validator: validator,
              onChanged: onChanged,
              onTap: onTap,
              minLines: obscureText ? 1 : minLines,
              maxLines: obscureText ? 1 : maxLines,
              keyboardType: keyboardType,
              readOnly: isReadonly,
              obscureText: obscureText,
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';

class CustomDropdownMenuItem extends StatelessWidget {
  final String label;
  final String? selectedValue;
  final List<Map<String, dynamic>> items;
  final bool isRequired;
  final String? hintText;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;

  const CustomDropdownMenuItem({
    super.key,
    required this.label,
    this.isRequired = false,
    this.hintText,
    this.onChanged,
    this.validator,
    required this.items,
    this.selectedValue,
  });

  @override
  Widget build(BuildContext context) {
    return FormField(
      validator: validator,
      initialValue: selectedValue,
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
            DropdownButtonFormField(
              value: selectedValue,
              isExpanded: true,
              dropdownColor: Colors.white,
              elevation: 4,
              menuMaxHeight: 300,
              validator: validator,
              items: items.map<DropdownMenuItem<String>>((
                Map<String, dynamic> option,
              ) {
                return DropdownMenuItem<String>(
                  value: option['value']?.toString(),
                  child: Text(
                    option['label']?.toString() ?? '',
                    style: TextStyle(
                      fontFamily: 'Onest',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.blackColor,
                    ),
                  ),
                );
              }).toList(),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: hasErr ? AppTheme.dangerColor : Colors.grey.shade600,
                size: 24,
              ),
              hint: Text(
                hintText ?? "",
                style: TextStyle(
                  color: AppTheme.placeholderColor,
                  fontFamily: 'Onest',
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                ),
              ),
              onChanged: (value) {
                onChanged?.call(value);
              },
            ),
          ],
        );
      },
    );
  }
}

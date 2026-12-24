import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';

class CustomDatePicker extends StatefulWidget {
  final String label;
  final DateTime? controller;
  final bool isRequired;
  final bool isReadonly;
  final String? hintText;
  final DateTime? minDate;
  final DateTime? maxDate;
  // final String? Function(String?)? validator;
  final void Function(DateTime)? onPressed;
  const CustomDatePicker({
    super.key,
    required this.controller,
    required this.label,
    this.isRequired = false,
    this.isReadonly = false,
    this.hintText,
    this.minDate,
    this.maxDate,
    this.onPressed,
  });

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  @override
  Widget build(BuildContext context) {
    bool isNotEmpty = widget.controller != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: widget.label,
            style: TextStyle(
              color: AppTheme.blackColor,
              fontFamily: 'Onest',
              fontWeight: FontWeight.w500,
            ),
            // style:
            children: [
              if (widget.isRequired)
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
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15.0),
            onTap: _showDatePicker,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: Color(0xFFFF4F4F4),
                border: Border.all(color: Color(0xFFFCFCFCF)),
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: Text(
                isNotEmpty
                    ? DateFormat.MMMMEEEEd('id_ID').format(widget.controller!)
                    : 'dd/mm/yyyy',
                style: TextStyle(
                  color: isNotEmpty ? AppTheme.blackColor : Color(0xFFF716C67),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showDatePicker() {
    DateTime tmpDate = widget.controller ?? DateTime.now();

    showModalBottomSheet(
      backgroundColor: Color(0xFFFFFFFFF),
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(15.0),
            child: SizedBox(
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => {Navigator.pop(context)},
                        icon: Icon(Icons.close),
                        color: AppTheme.blackColor,
                      ),
                      Text(
                        "Pilih tanggal",
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w600,
                          fontSize: 20.0,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: tmpDate,
                      minimumDate: widget.minDate,
                      maximumDate: widget.maxDate,
                      onDateTimeChanged: (DateTime newDate) {
                        tmpDate = newDate;
                      },
                    ),
                  ),
                  CustomFilledButton(
                    btnWidth: 'full',
                    label: "Pilih tanggal",
                    onPressed: () => {
                      widget.onPressed?.call(tmpDate),
                      Navigator.pop(context),
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

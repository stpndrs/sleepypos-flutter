import 'package:flutter/material.dart';

class CustomCategoryFilters extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final void Function(String) onTap;
  final String selectedValue;

  const CustomCategoryFilters({
    super.key,
    required this.items,
    required this.onTap,
    required this.selectedValue,
  });

  @override
  State<CustomCategoryFilters> createState() => _CustomCategoryFiltersState();
}

class _CustomCategoryFiltersState extends State<CustomCategoryFilters> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: widget.items.map((Map<String, dynamic> item) {
          bool isItemSelected = item['value'] == widget.selectedValue;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  widget.onTap.call(item['value']);
                },
                borderRadius: BorderRadius.circular(20.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isItemSelected
                        ? Color(0xFFFFF0E6)
                        : Color(0xFFFFFFFF),
                    border: Border.all(
                      color: isItemSelected
                          ? Color(0xFFFFD4BA)
                          : Color(0xFFECECEC),
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Text(
                    "${item['label']} ${item['total']}",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: isItemSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isItemSelected
                          ? Color(0xFFA43D00)
                          : Color(0xFF716C67),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

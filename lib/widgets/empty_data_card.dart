import 'package:flutter/material.dart';

class EmptyDataCard extends StatelessWidget {
  final String message;
  const EmptyDataCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Card.outlined(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.0),
          side: BorderSide(width: .8, color: Color(0xFFE8E4E0)),
        ),
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.only(bottom: 20.0, top: 20.0),
          child: Center(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.red,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

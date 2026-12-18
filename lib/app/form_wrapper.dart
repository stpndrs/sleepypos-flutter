import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sleepypos/app/theme.dart';

class FormWrapper extends StatelessWidget {
  final Widget content;
  final String pageTitle;

  const FormWrapper({
    super.key,
    required this.content,
    required this.pageTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () => Navigator.pop(context),
          child: Center(
            child: SvgPicture.asset(
              "assets/icons/arrow-left.svg",
              width: 26,
              height: 26,
            ),
          ),
        ),
        title: Text(
          pageTitle,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 20,
            color: AppTheme.blackColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: content,
        ),
      ),
    );
  }
}

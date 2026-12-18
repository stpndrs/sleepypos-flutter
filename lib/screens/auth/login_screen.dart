import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  List<Map<String, String>> errors = [];
  String? _generalErrorMessage;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _getError(String field) {
    for (final err in errors) {
      if (err.containsKey(field)) {
        return err[field];
      }
    }
    return null;
  }

  void _clearErrors(String field) {
    if (_getError(field) != null) {
      setState(() {
        errors.removeWhere((err) => err.containsKey(field));
      });
      _formKey.currentState!.validate();
    }
  }

  void fetchApi() {
    setState(() {
      errors.clear();
      _generalErrorMessage = null;
    });

    if (_usernameController.text.trim().isEmpty) {
      errors.add({"username": "Username wajib diisi"});
    }
    if (_passwordController.text.isEmpty) {
      errors.add({"password": "Password wajib diisi"});
    }

    if (errors.isNotEmpty) {
      setState(() {
        _generalErrorMessage = errors.isNotEmpty
            ? "Username dan password wajib diisi"
            : null;
      });
      _formKey.currentState!.validate();
      if (!mounted) return; // cek apakah layar masih aktif melalui mounted

      CustomSnackbar.danger(context, _generalErrorMessage!);
    } else {
      // jika sukses, redirect ke dashboard
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/dashboard',
        (route) => false,
      );
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    fetchApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 150),
            child: Center(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: 'Sleepy',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 35,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.blackColor,
                          ),
                          children: [
                            const TextSpan(
                              text: 'POS',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 35,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Image.asset('assets/images/logo.png', height: 50),
                    ],
                  ),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 15),
                        Text(
                          'Akses Pengguna',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.blackColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          controller: _usernameController,
                          label: "Username",
                          isRequired: false,
                          hintText: "Username",
                          onChanged: (_) => _clearErrors("username"),
                          validator: (_) => _getError("username"),
                          keyboardType: TextInputType.text,
                        ),
                        const SizedBox(height: 30),
                        CustomTextField(
                          controller: _passwordController,
                          label: "Password",
                          isRequired: false,
                          hintText: "Password",
                          onChanged: (_) => _clearErrors("password"),
                          validator: (_) => _getError("password"),
                          keyboardType: TextInputType.visiblePassword,
                        ),
                        const SizedBox(height: 40),
                        CustomFilledButton(
                          label: "Masuk",
                          onPressed: () {
                            _submit();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/locale_provider.dart';
import '../../services/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstC = TextEditingController();
  final _lastC = TextEditingController();
  final _userC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _passC = TextEditingController();
  bool _loading = false;
  bool _obscureText = true;

  @override
  void dispose() {
    _firstC.dispose();
    _lastC.dispose();
    _userC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _passC.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
    ));
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.register(
        firstName: _firstC.text.trim(),
        lastName: _lastC.text.trim(),
        username: _userC.text.trim(),
        email: _emailC.text.trim(),
        phoneNumber: _phoneC.text.trim(),
        password: _passC.text,
      );
      if (!mounted) return;
      _showSnack('Account created successfully, you can now log in.',
          isError: false);
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (e) {
      _showSnack('An unexpected connection error occurred: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.createNewAccount),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              final provider = Provider.of<LocaleProvider>(context, listen: false);
              if (provider.locale.languageCode == 'en') {
                provider.setLocale(const Locale('ar'));
              } else {
                provider.setLocale(const Locale('en'));
              }
            },
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          children: [
            const SizedBox(height: 20),
            Image.asset(
              'assets/images/icon.png',
              height: 120,
            ),
            const SizedBox(height: 20),
            TextFormField(
                controller: _firstC,
                decoration: InputDecoration(
                    labelText: localizations.firstName,
                    prefixIcon: const Icon(Icons.person_outline),
                    border: const OutlineInputBorder()),
                validator: (v) => v!.trim().isEmpty ? localizations.required : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: _lastC,
                decoration: InputDecoration(
                    labelText: localizations.lastName,
                    prefixIcon: const Icon(Icons.person_outline),
                    border: const OutlineInputBorder()),
                validator: (v) => v!.trim().isEmpty ? localizations.required : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: _userC,
                decoration: InputDecoration(
                    labelText: localizations.username,
                    prefixIcon: const Icon(Icons.account_circle_outlined),
                    border: const OutlineInputBorder()),
                validator: (v) => v!.trim().isEmpty ? localizations.required : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: _emailC,
                decoration: InputDecoration(
                    labelText: localizations.email,
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: const OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.trim().isEmpty ? localizations.required : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: _phoneC,
                decoration: InputDecoration(
                    labelText: localizations.phoneNumberOptional,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: const OutlineInputBorder()),
                keyboardType: TextInputType.phone),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passC,
              decoration: InputDecoration(
                labelText: localizations.password,
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                ),
              ),
              obscureText: _obscureText,
              validator: (v) => v!.length < 6
                  ? localizations.passwordMinChars
                  : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _register,
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(localizations.createAccount),
            ),
          ],
        ),
      ),
    );
  }
}
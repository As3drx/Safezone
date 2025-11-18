import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../../providers/locale_provider.dart';
import '../../services/auth_service.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idC = TextEditingController();
  final _passC = TextEditingController();
  bool _loading = false;
  bool _obscureText = true;

  @override
  void dispose() {
    _idC.dispose();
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

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final user = await AuthService.instance.login(
        identifier: _idC.text.trim(),
        password: _passC.text,
      );

      // notification in background
      if (fcmToken != null) {
        AuthService.instance.updateFcmToken(fcmToken!);
      }

      if (!mounted) return;

      _showSnack('Welcome back, ${user.firstName}!', isError: false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (e) {
      _showSnack('An unexpected connection error occurred: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.login),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              final provider =
                  Provider.of<LocaleProvider>(context, listen: false);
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
            const SizedBox(height: 40),
            Image.asset(
              'assets/images/icon.png',
              height: 150,
            ),
            const SizedBox(height: 20),
            Text(
              localizations.welcomeToSafeZone,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 30),
            TextFormField(
              controller: _idC,
              decoration: InputDecoration(
                labelText: localizations.usernameOrEmail,
                prefixIcon: const Icon(Icons.person_outline),
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  v!.trim().isEmpty ? localizations.thisFieldIsRequired : null,
            ),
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
              validator: (v) =>
                  v!.isEmpty ? localizations.thisFieldIsRequired : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _login,
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(localizations.login),
            ),
            TextButton(
              onPressed: _loading
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      );
                    },
              child: Text(localizations.dontHaveAnAccount),
            )
          ],
        ),
      ),
    );
  }
}

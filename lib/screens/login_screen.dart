import 'package:flutter/material.dart';

import '../services/store.dart';

/// Sign in with an email, or create an account. One screen does both.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.store});

  final Store store;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  bool creatingAccount = false;
  bool isDriver = false;
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => error = 'Type a real email address.');
      return;
    }

    String? result;
    if (creatingAccount) {
      final name = nameController.text.trim();
      final phone = phoneController.text.trim();
      if (name.isEmpty) {
        setState(() => error = 'Type your name.');
        return;
      }
      if (phone.isEmpty) {
        setState(
          () => error = 'Type your phone number, so riders can reach you.',
        );
        return;
      }
      result = await widget.store.signUp(
        name: name,
        email: email,
        phone: phone,
        isDriver: isDriver,
      );
    } else {
      result = await widget.store.signIn(email);
    }

    if (!mounted) return;
    setState(() => error = result);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  Icons.directions_car_filled,
                  size: 40,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Campus Carpool',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Share the ride to campus, split the fare.',
                style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 36),

              if (creatingAccount) ...[
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),

              if (creatingAccount) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  value: isDriver,
                  onChanged: (v) => setState(() => isDriver = v),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('I drive and can offer rides'),
                  subtitle: Text(
                    'You can still book a seat on someone else’s ride.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],

              if (error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 18,
                        color: scheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          error!,
                          style: TextStyle(color: scheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),
              FilledButton(
                onPressed: submit,
                child: Text(creatingAccount ? 'Create account' : 'Sign in'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() {
                  creatingAccount = !creatingAccount;
                  error = null;
                }),
                child: Text(
                  creatingAccount
                      ? 'I already have an account'
                      : 'New here? Create an account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../../widgets/text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mobileController = TextEditingController();

  UserRole _selectedRole = UserRole.mureed;
  String? _selectedMurshidId;

  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final userService = context.read<UserService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.yellow.shade100,
              Colors.green.shade100,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _nameController,
                  labelText: 'Name',
                  validator: (v) => v!.isEmpty ? 'Enter your name' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _emailController,
                  labelText: 'Email',
                  validator: (v) => v!.isEmpty ? 'Enter your email' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _passwordController,
                  obscureText: true,
                  labelText: 'Password',
                  validator: (v) => v!.isEmpty ? 'Enter password' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _mobileController,
                  labelText: 'Mobile Number',
                  validator: (v) => v!.isEmpty ? 'Enter mobile number' : null,
                ),
                const SizedBox(height: 12),

                // Role Dropdown
                DropdownButtonFormField<UserRole>(
                  initialValue: _selectedRole,
                  decoration: const InputDecoration(labelText: 'Role'),
                  onChanged: (v) => setState(() => _selectedRole = v!),
                  items: UserRole.values
                      .where((role) => role != UserRole.superAdmin)
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.toString().split('.').last),
                          ))
                      .toList(),
                ),

                const SizedBox(height: 12),

                // Murshid selection (only for mureed)
                if (_selectedRole == UserRole.mureed)
                  StreamBuilder<List<AppUser>>(
                    stream: userService.getApprovedMurshids(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final murshids = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        initialValue: _selectedMurshidId,
                        decoration: const InputDecoration(labelText: 'Select Murshid'),
                        validator: (v) => v == null ? 'Please select a Murshid' : null,
                        onChanged: (v) => setState(() => _selectedMurshidId = v),
                        items: murshids
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.id,
                                child: Text(m.displayName),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),

                const SizedBox(height: 30),

                // Submit Button
                ElevatedButton(
                  onPressed: _loading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;

                          setState(() => _loading = true);
                          final messenger = ScaffoldMessenger.of(context);
                          final router = GoRouter.of(context);

                          try {
                            await authService.signUp(
                              name: _nameController.text.trim(),
                              email: _emailController.text.trim(),
                              password: _passwordController.text.trim(),
                              mobileNumber: _mobileController.text.trim(),
                              role: _selectedRole,
                              murshidId: _selectedRole == UserRole.mureed
                                  ? _selectedMurshidId
                                  : null,
                            );

                            router.go('/');
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          } finally {
                            if (mounted) setState(() => _loading = false);
                          }
                        },
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign Up'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

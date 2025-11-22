
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AppUser?>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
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
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Name: ${user?.displayName ?? 'N/A'}'),
              Text('Email: ${user?.email ?? 'N/A'}'),
              Text('Role: ${user?.role.toString().split('.').last ?? 'N/A'}'),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ClientScreen extends StatelessWidget {
  const ClientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Dashboard'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Welcome, Client!'),
            ElevatedButton(
              onPressed: () => context.go('/users'),
              child: const Text('View Users'),
            ),
            ElevatedButton(
              onPressed: () => context.go('/tasks'),
              child: const Text('View Tasks'),
            ),
          ],
        ),
      ),
    );
  }
}

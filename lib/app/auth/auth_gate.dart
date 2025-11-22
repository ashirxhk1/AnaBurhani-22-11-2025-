import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../screens/home_screen.dart';
import '../services/fcm_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appUser = Provider.of<AppUser?>(context);
    if (appUser != null) {
      final fcmService = Provider.of<FcmService>(context, listen: false);
      fcmService.init(appUser.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appUser = Provider.of<AppUser?>(context);

    if (appUser == null) {
      // This will be handled by the router redirect, 
      // but as a fallback, show a loading indicator.
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else {
      return const HomeScreen();
    }
  }
}

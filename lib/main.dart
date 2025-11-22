
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/app_user.dart';
import 'app/routing/app_router.dart';
import 'app/services/auth_service.dart';
import 'app/services/chat_service.dart';
import 'app/services/notification_service.dart';
import 'app/services/task_service.dart';
import 'app/services/user_service.dart';
import 'app/theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService().initNotifications();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final AuthService _authService = AuthService();

  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => _authService),
        Provider<UserService>(create: (_) => UserService()),
        Provider<TaskService>(create: (_) => TaskService()),
        Provider<ChatService>(create: (_) => ChatService()),
        StreamProvider<AppUser?>(
          create: (context) => _authService.authStateChanges.asyncMap(
              (user) => user != null ? UserService().getUser(user.uid) : null),
          initialData: null,
        ),
      ],
      child: Builder(builder: (context) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Murshid Mureed',
          theme: AppTheme.lightTheme,
          routerConfig: AppRouter(authService: _authService).router,
        );
      }),
    );
  }
}

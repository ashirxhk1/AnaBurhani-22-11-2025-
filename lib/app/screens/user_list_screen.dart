
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../services/user_service.dart';

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userService = Provider.of<UserService>(context, listen: false);
    final currentUser = Provider.of<AppUser?>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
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
        child: StreamBuilder<List<AppUser>>(
          stream: _getAllUsers(userService, currentUser),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final users = snapshot.data!;
            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text(user.email),
                  onTap: () {
                    // Navigate to chat screen
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Stream<List<AppUser>> _getAllUsers(
      UserService userService, AppUser? currentUser) {
    if (currentUser == null) {
      return const Stream.empty();
    }

    final mureedsStream = userService.getUsersByRole(UserRole.mureed);
    final murshidsStream = userService.getUsersByRole(UserRole.murshid);

    return mureedsStream.asyncMap((mureeds) async {
      final murshids = await murshidsStream.first;
      return [...mureeds, ...murshids];
    });
  }
}

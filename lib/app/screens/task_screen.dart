import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../models/task.dart';
import '../services/task_service.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<AppUser?>(context);

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    return DefaultTabController(
      length: currentUser.role == UserRole.murshid ? 2 : 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tasks'),
          bottom: TabBar(
            tabs: [
              const Tab(text: 'My Tasks'),
              if (currentUser.role == UserRole.murshid)
                const Tab(text: 'Assigned Tasks'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMureedTasks(context, currentUser),
            if (currentUser.role == UserRole.murshid)
              _buildMurshidTasks(context, currentUser.id)
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // 🟢 MUREED VIEW – SHOW TASKS ASSIGNED TO THIS MUREED
  // ----------------------------------------------------------
  Widget _buildMureedTasks(BuildContext context, AppUser user) {
    final taskService = Provider.of<TaskService>(context, listen: false);

    return StreamBuilder<List<Task>>(
      stream: taskService.getTasksForMureed(user.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = snapshot.data!;
        if (tasks.isEmpty) {
          return const Center(child: Text('No tasks assigned.'));
        }

        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];

            return FutureBuilder<bool>(
              future: taskService.isTaskCompleted(
                task.id,
                user.id,
                DateTime.now(),
              ),
              builder: (context, completedSnap) {
                final completed = completedSnap.data == true;

                return ListTile(
                  title: Text(task.title),
                  subtitle: Text(task.description),
                  trailing: Checkbox(
                    value: completed,
                    onChanged: (value) {
                      if (value == true) {
                        taskService.markTaskComplete(
                          taskId: task.id,
                          mureedId: user.id,
                          date: DateTime.now(),
                        );
                      } else {
                        taskService.unmarkTaskComplete(
                          taskId: task.id,
                          mureedId: user.id,
                          date: DateTime.now(),
                        );
                      }
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ----------------------------------------------------------
  // 🔵 MURSHID VIEW – SHOW TASKS ASSIGNED BY THIS MURSHID
  // ----------------------------------------------------------
  Widget _buildMurshidTasks(BuildContext context, String murshidId) {
    final taskService = Provider.of<TaskService>(context, listen: false);

    return StreamBuilder<List<Task>>(
      stream: taskService.getTasksAssignedByMurshid(murshidId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = snapshot.data!;
        if (tasks.isEmpty) {
          return const Center(child: Text('No tasks assigned yet.'));
        }

        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return ListTile(
              title: Text(task.title),
              subtitle: Text(
                "Assigned to ${task.assignedToMureedIds.length} mureeds",
              ),
            );
          },
        );
      },
    );
  }
}

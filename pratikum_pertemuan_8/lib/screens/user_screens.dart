import 'package:flutter/material.dart';

import '../config/nim_config.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import '../widgets/common_widgets.dart';
import 'user_api_tester_screen.dart';

// =============================================================================
// DAFTAR USER
// =============================================================================
class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late Future<List<User>> _futureUsers = UserService.getUsers();

  void _refresh() => setState(() {
    _futureUsers = UserService.getUsers();
  });

  Future<void> _openDetail(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserDetailScreen(userId: id)),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'user-fab',
        icon: const Icon(Icons.api),
        label: const Text('Test API User'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UserApiTesterScreen()),
          );
          _refresh();
        },
      ),
      body: Column(
        children: [
          IdLookupBar(
            label: 'ID User',
            initialId: NimConfig.userId,
            onSubmit: _openDetail,
          ),
          Expanded(
            child: FutureBuilder<List<User>>(
              future: _futureUsers,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: cleanError(snapshot.error!),
                    onRetry: _refresh,
                  );
                }
                final users = snapshot.data ?? [];
                if (users.isEmpty) {
                  return const Center(child: Text('Belum ada data User'));
                }
                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: users.length,
                    itemBuilder: (context, i) {
                      final u = users[i];
                      final isNim = u.id == NimConfig.userId;
                      return Card(
                        color: isNim
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                        child: ListTile(
                          leading: CircleAvatar(child: Text('${u.id}')),
                          title: Text(
                            u.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${u.email}\n${u.city}'),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openDetail(u.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// DETAIL USER BERDASARKAN ID
// =============================================================================
class UserDetailScreen extends StatelessWidget {
  final int userId;

  const UserDetailScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail User #$userId')),
      body: FutureBuilder<User>(
        future: UserService.getUser(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(message: cleanError(snapshot.error!));
          }
          final u = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    DetailRow(icon: Icons.tag, label: 'ID', value: '${u.id}'),
                    DetailRow(icon: Icons.person, label: 'Name', value: u.name),
                    DetailRow(
                      icon: Icons.email,
                      label: 'Email',
                      value: u.email,
                    ),
                    DetailRow(
                      icon: Icons.location_city,
                      label: 'City',
                      value: u.city,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

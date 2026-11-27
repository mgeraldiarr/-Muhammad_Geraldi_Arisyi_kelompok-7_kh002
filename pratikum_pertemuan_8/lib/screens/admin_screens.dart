import 'package:flutter/material.dart';

import '../config/nim_config.dart';
import '../models/admin.dart';
import '../services/admin_service.dart';
import '../widgets/common_widgets.dart';

/// Dialog konfirmasi + proses DELETE Admin. Mengembalikan true jika terhapus.
Future<bool> confirmAndDeleteAdmin(BuildContext context, Admin admin) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus Admin?'),
      content: Text(
        'Data admin "${admin.name}" (ID ${admin.id}) akan dihapus.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (ok != true) return false;

  final deleted = await AdminService.deleteAdmin(admin.id);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'DELETE berhasil: Admin ID ${admin.id} dihapus'
              : 'DELETE gagal: Admin ID ${admin.id} tidak ditemukan',
        ),
      ),
    );
  }
  return deleted;
}

// =============================================================================
// DAFTAR ADMIN
// =============================================================================
class AdminListPage extends StatefulWidget {
  const AdminListPage({super.key});

  @override
  State<AdminListPage> createState() => _AdminListPageState();
}

class _AdminListPageState extends State<AdminListPage> {
  late Future<List<Admin>> _futureAdmins = AdminService.getAdmins();

  void _refresh() => setState(() {
    _futureAdmins = AdminService.getAdmins();
  });

  Future<void> _openDetail(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdminDetailScreen(adminId: id)),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IdLookupBar(
          label: 'ID Admin',
          initialId: NimConfig.adminId,
          onSubmit: _openDetail,
        ),
        Expanded(
          child: FutureBuilder<List<Admin>>(
            future: _futureAdmins,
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
              final admins = snapshot.data ?? [];
              if (admins.isEmpty) {
                return const Center(child: Text('Belum ada data Admin'));
              }
              return RefreshIndicator(
                onRefresh: () async => _refresh(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: admins.length,
                  itemBuilder: (context, i) {
                    final a = admins[i];
                    final isNim = a.id == NimConfig.adminId;
                    return Card(
                      color: isNim
                          ? Theme.of(context).colorScheme.tertiaryContainer
                          : null,
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${a.id}')),
                        title: Text(
                          a.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${a.email}\n${a.department}'),
                        isThreeLine: true,
                        onTap: () => _openDetail(a.id),
                        trailing: IconButton(
                          key: Key('delete-admin-${a.id}'),
                          tooltip: 'Hapus admin',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            if (await confirmAndDeleteAdmin(context, a)) {
                              _refresh();
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// DETAIL ADMIN BERDASARKAN ID (+ tombol hapus)
// =============================================================================
class AdminDetailScreen extends StatelessWidget {
  final int adminId;

  const AdminDetailScreen({super.key, required this.adminId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail Admin #$adminId')),
      body: FutureBuilder<Admin>(
        future: AdminService.getAdmin(adminId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(message: cleanError(snapshot.error!));
          }
          final a = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    DetailRow(icon: Icons.tag, label: 'ID', value: '${a.id}'),
                    DetailRow(icon: Icons.badge, label: 'Name', value: a.name),
                    DetailRow(
                      icon: Icons.email,
                      label: 'Email',
                      value: a.email,
                    ),
                    DetailRow(
                      icon: Icons.apartment,
                      label: 'Department',
                      value: a.department,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.delete),
                label: const Text('Hapus Admin (DELETE)'),
                onPressed: () async {
                  if (await confirmAndDeleteAdmin(context, a) &&
                      context.mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

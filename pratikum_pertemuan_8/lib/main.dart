import 'package:flutter/material.dart';

import 'config/nim_config.dart';
import 'screens/admin_screens.dart';
import 'screens/user_screens.dart';
import 'services/admin_service.dart';
import 'services/user_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'User & Admin API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  // Key dipakai agar halaman dibangun ulang (refresh) setelah reset data.
  Key _userKey = UniqueKey();
  Key _adminKey = UniqueKey();

  Future<void> _resetData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset data?'),
        content: const Text(
          'Data User dan Admin akan dikembalikan ke kondisi awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await UserService.resetToDefault();
    await AdminService.resetToDefault();
    setState(() {
      _userKey = UniqueKey();
      _adminKey = UniqueKey();
    });
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil di-reset')));
    }
  }

  Future<void> _showStorageInfo() async {
    final userPath = await UserService.getJsonFilePath();
    final adminPath = await AdminService.getJsonFilePath();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Info Praktikum'),
        content: SelectableText(
          'NIM      : ${NimConfig.nim}\n'
          'Nama     : ${NimConfig.nama}\n'
          'Nilai N  : ${NimConfig.nilaiN}\n'
          'ID User  : 1499 + 054 = ${NimConfig.userId}\n'
          'ID Admin : 792 + 054 = ${NimConfig.adminId}\n\n'
          'File User:\n$userPath\n\nFile Admin:\n$adminPath',
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Daftar User' : 'Daftar Admin'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Info NIM & lokasi file',
            icon: const Icon(Icons.info_outline),
            onPressed: _showStorageInfo,
          ),
          IconButton(
            tooltip: 'Reset data',
            icon: const Icon(Icons.restore),
            onPressed: _resetData,
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          UserListPage(key: _userKey),
          AdminListPage(key: _adminKey),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'User'),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
        ],
      ),
    );
  }
}

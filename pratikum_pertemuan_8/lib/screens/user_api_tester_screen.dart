import 'dart:convert';

import 'package:flutter/material.dart';

import '../config/nim_config.dart';
import '../services/user_service.dart';
import '../widgets/common_widgets.dart';

/// Halaman pengujian operasi CRUD User: GET, POST, PUT, PATCH, DELETE.
class UserApiTesterScreen extends StatefulWidget {
  const UserApiTesterScreen({super.key});

  @override
  State<UserApiTesterScreen> createState() => _UserApiTesterScreenState();
}

class _UserApiTesterScreenState extends State<UserApiTesterScreen> {
  static const _methods = {
    'GET': 'Mengambil data User berdasarkan ID.',
    'POST':
        'Menambahkan User baru dengan ID dari NIM (1499 + N = ${NimConfig.userId}).',
    'PUT': 'Memperbarui nama dan email User.',
    'PATCH': 'Memperbarui nama User dengan menambahkan " - Flutter Developer".',
    'DELETE': 'Menghapus User berdasarkan ID.',
  };

  String _method = 'GET';
  bool _loading = false;
  Object? _result;
  String? _error;

  final _idCtrl = TextEditingController(text: '${NimConfig.userId}');
  final _nameCtrl = TextEditingController(text: NimConfig.nama);
  final _emailCtrl = TextEditingController(text: 'geraldi@example.com');
  final _cityCtrl = TextEditingController(text: 'Jakarta');

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  bool get _needsId => _method != 'POST';
  bool get _needsNameEmail => _method == 'POST' || _method == 'PUT';

  Future<void> _send() async {
    final id = int.tryParse(_idCtrl.text.trim());
    if (_needsId && id == null) {
      return _snack('Masukkan ID User yang valid');
    }
    if (_needsNameEmail &&
        (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty)) {
      return _snack('Nama dan email tidak boleh kosong');
    }

    setState(() {
      _loading = true;
      _result = null;
      _error = null;
    });

    try {
      final Object response;
      switch (_method) {
        case 'GET':
          response = (await UserService.getUser(id!)).toJson();
        case 'POST':
          response = (await UserService.createUser(
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            city: _cityCtrl.text.trim(),
          )).toJson();
        case 'PUT':
          response = (await UserService.updateUser(
            id!,
            _nameCtrl.text.trim(),
            _emailCtrl.text.trim(),
          )).toJson();
        case 'PATCH':
          response = (await UserService.patchUser(id!)).toJson();
        default: // DELETE
          final ok = await UserService.deleteUser(id!);
          response = {
            'success': ok,
            'message': ok
                ? 'User ID $id berhasil dihapus'
                : 'User ID $id tidak ditemukan',
          };
      }
      setState(() => _result = response);
    } catch (e) {
      setState(() => _error = cleanError(e));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    TextInputType? type,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextField(
      controller: c,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Test API User')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: [
              for (final m in _methods.keys)
                ButtonSegment(value: m, label: Text(m)),
            ],
            selected: {_method},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() {
              _method = s.first;
              _result = null;
              _error = null;
            }),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('$_method: ${_methods[_method]}'),
          ),
          const SizedBox(height: 16),
          if (_needsId)
            _field(
              _idCtrl,
              'User ID',
              Icons.numbers,
              type: TextInputType.number,
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Chip(
                avatar: Icon(Icons.tag, size: 18),
                label: Text('ID otomatis dari NIM: ${NimConfig.userId}'),
              ),
            ),
          if (_needsNameEmail) ...[
            _field(_nameCtrl, 'Name', Icons.person),
            _field(
              _emailCtrl,
              'Email',
              Icons.email,
              type: TextInputType.emailAddress,
            ),
          ],
          if (_method == 'POST') _field(_cityCtrl, 'City', Icons.location_city),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _loading ? null : _send,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            label: Text(_loading ? 'Mengirim...' : 'Kirim $_method'),
          ),
          if (_result != null || _error != null) ...[
            const SizedBox(height: 24),
            const Text(
              'Response',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (_error != null ? Colors.red : Colors.green).withValues(
                  alpha: 0.08,
                ),
                border: Border.all(
                  color: _error != null ? Colors.red : Colors.green,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                _error ?? const JsonEncoder.withIndent('  ').convert(_result),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

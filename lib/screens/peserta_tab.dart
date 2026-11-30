import 'package:flutter/material.dart';
import '../models/peserta.dart';
import '../services/peserta_service.dart';
import 'peserta_form_screen.dart';

class PesertaTab extends StatefulWidget {
  const PesertaTab({super.key});

  @override
  State<PesertaTab> createState() => _PesertaTabState();
}

class _PesertaTabState extends State<PesertaTab> {
  List<Peserta> _data = [];
  String _keyword = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await PesertaService.getAll(keyword: _keyword);
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
    });
  }

  Future<void> _openForm([Peserta? p]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PesertaFormScreen(peserta: p)),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(Peserta p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus peserta?'),
        content: Text(
          '${p.nama} (${p.nim}) akan dihapus beserta data pendaftarannya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await PesertaService.hapus(p.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Peserta dihapus')));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari nama atau NIM',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) {
                _keyword = v;
                _load();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _data.isEmpty
                    ? const Center(child: Text('Belum ada peserta'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: _data.length,
                        itemBuilder: (context, i) {
                          final p = _data[i];
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text(p.nama[0].toUpperCase()),
                            ),
                            title: Text(p.nama),
                            subtitle: Text('${p.nim} • ${p.prodi}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _openForm(p),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _delete(p),
                                ),
                              ],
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
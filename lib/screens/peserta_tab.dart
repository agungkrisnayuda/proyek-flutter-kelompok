import 'package:flutter/material.dart';
import '../models/peserta.dart';
import '../services/peserta_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'peserta_form_screen.dart';
import 'presensi_widgets.dart';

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
        content: Text('Peserta "${p.nama}" (${p.nim}) akan dihapus.'),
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

    final error = await PesertaService.hapus(p.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Peserta dihapus')));
    if (error == null) _load();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final adaCari = _keyword.trim().isNotEmpty;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              hintText: 'Cari nama atau NIM',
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
                    ? EmptyState(
                        icon: adaCari ? Icons.search_off : Icons.groups_outlined,
                        title: adaCari
                            ? 'Peserta tidak ditemukan'
                            : 'Belum ada peserta',
                        message: adaCari
                            ? null
                            : 'Tambahkan peserta dengan tombol di bawah.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 4, bottom: 96),
                        itemCount: _data.length,
                        itemBuilder: (context, i) {
                          final p = _data[i];
                          return AppCard(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 5,
                            ),
                            padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                            child: Row(
                              children: [
                                InitialAvatar(name: p.nama, size: 46),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.nama,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(p.nim, style: tt.bodySmall),
                                      Text(
                                        p.prodi,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Opsi',
                                  icon: Icon(
                                    Icons.more_vert,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  onSelected: (v) {
                                    if (v == 'ubah') {
                                      _openForm(p);
                                    } else {
                                      _delete(p);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem<String>(
                                      value: 'ubah',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit_outlined, size: 20),
                                          SizedBox(width: 12),
                                          Text('Ubah'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem<String>(
                                      value: 'hapus',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_outline, size: 20),
                                          SizedBox(width: 12),
                                          Text('Hapus'),
                                        ],
                                      ),
                                    ),
                                  ],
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

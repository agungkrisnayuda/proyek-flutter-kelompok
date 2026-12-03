import 'package:flutter/material.dart';
import '../models/peserta.dart';
import '../services/peserta_service.dart';

class PendaftaranTab extends StatefulWidget {
  const PendaftaranTab({super.key});

  @override
  State<PendaftaranTab> createState() => _PendaftaranTabState();
}

class _PendaftaranTabState extends State<PendaftaranTab> {
  List<Map<String, Object?>> _events = [];
  List<Peserta> _peserta = [];
  List<Map<String, Object?>> _pendaftar = [];
  int? _eventId;
  int? _pesertaId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final events = await PesertaService.getEvents();
    final peserta = await PesertaService.getAll();
    if (!mounted) return;
    setState(() {
      _events = events;
      _peserta = peserta;
      _loading = false;
    });
  }

  Future<void> _loadPendaftar() async {
    if (_eventId == null) return;
    final data = await PesertaService.getPendaftar(_eventId!);
    if (!mounted) return;
    setState(() => _pendaftar = data);
  }

  int get _kuota {
    final found = _events.where((x) => x['id'] == _eventId);
    return found.isEmpty ? 0 : found.first['kuota'] as int;
  }

  void _pesan(String teks, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(teks),
      backgroundColor: error ? Colors.red.shade700 : null,
    ));
  }

  Future<void> _daftar() async {
    if (_eventId == null || _pesertaId == null) {
      _pesan('Pilih event dan peserta dulu', error: true);
      return;
    }
    final error = await PesertaService.daftarkan(_eventId!, _pesertaId!);
    if (!mounted) return;
    if (error != null) {
      _pesan(error, error: true);
      return;
    }
    _pesan('Peserta berhasil didaftarkan');
    setState(() => _pesertaId = null);
    _loadPendaftar();
  }

  Future<void> _batalkan(Map<String, Object?> r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan pendaftaran?'),
        content: Text(
          'Pendaftaran "${r['nama']}" pada event ini akan dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await PesertaService.batalkan(r['pendaftaran_id'] as int);
    if (!mounted) return;
    _pesan('Pendaftaran dibatalkan');
    _loadPendaftar();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_events.isEmpty || _peserta.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _events.isEmpty
                ? 'Belum ada event. Tambahkan event terlebih dahulu.'
                : 'Belum ada peserta. Tambahkan peserta di menu Peserta.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final terisi = _pendaftar.length;
    final kuota = _kuota;
    final penuh = _eventId != null && terisi >= kuota;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Event',
              border: OutlineInputBorder(),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                value: _eventId,
                hint: const Text('Pilih event'),
                items: _events
                    .map((e) => DropdownMenuItem<int>(
                          value: e['id'] as int,
                          child: Text(
                            '${e['nama']} (${e['tanggal']} ${e['jam']})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _eventId = v;
                    _pesertaId = null;
                  });
                  _loadPendaftar();
                },
              ),
            ),
          ),
          if (_eventId != null) ...[
            const SizedBox(height: 12),
            Text(
              'Terisi $terisi / $kuota${penuh ? ' (PENUH)' : ''}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: penuh ? Colors.red : null,
              ),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: kuota == 0 ? 0 : (terisi / kuota).clamp(0.0, 1.0),
            ),
          ],
          const SizedBox(height: 16),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Peserta',
              border: OutlineInputBorder(),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                value: _pesertaId,
                hint: const Text('Pilih peserta'),
                items: _peserta
                    .map((p) => DropdownMenuItem<int>(
                          value: p.id,
                          child: Text(
                            '${p.nim} - ${p.nama}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _pesertaId = v),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _daftar,
            icon: const Icon(Icons.how_to_reg),
            label: const Text('Daftarkan'),
          ),
          const Divider(height: 32),
          Text('Daftar Pendaftar',
              style: Theme.of(context).textTheme.titleMedium),
          Expanded(
            child: _eventId == null
                ? const Center(child: Text('Pilih event untuk melihat pendaftar'))
                : _pendaftar.isEmpty
                    ? const Center(child: Text('Belum ada pendaftar'))
                    : ListView.builder(
                        itemCount: _pendaftar.length,
                        itemBuilder: (context, i) {
                          final r = _pendaftar[i];
                          return ListTile(
                            leading: CircleAvatar(child: Text('${i + 1}')),
                            title: Text('${r['nama']}'),
                            subtitle: Text('${r['nim']} • ${r['prodi']}'),
                            trailing: IconButton(
                              tooltip: 'Batalkan pendaftaran',
                              icon: const Icon(Icons.person_remove),
                              onPressed: () => _batalkan(r),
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
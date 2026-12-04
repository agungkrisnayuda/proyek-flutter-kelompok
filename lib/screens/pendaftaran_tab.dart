import 'package:flutter/material.dart';
import '../models/peserta.dart';
import '../services/peserta_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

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
    final cs = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        teks,
        style: TextStyle(color: error ? cs.onError : Colors.white),
      ),
      backgroundColor: error ? cs.error : null,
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

  Widget _pendaftarTile(Map<String, Object?> r) {
    final cs = context.cs;
    final tt = context.tt;
    return AppCard(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      child: Row(
        children: [
          InitialAvatar(name: '${r['nama']}', size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r['nama']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text('${r['nim']}', style: tt.bodySmall),
                Text(
                  '${r['prodi']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Batalkan pendaftaran',
            icon: Icon(Icons.person_remove_outlined, color: cs.error),
            onPressed: () => _batalkan(r),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_events.isEmpty || _peserta.isEmpty) {
      return EmptyState(
        icon: _events.isEmpty
            ? Icons.event_busy_outlined
            : Icons.person_off_outlined,
        title: _events.isEmpty ? 'Belum ada event' : 'Belum ada peserta',
        message: _events.isEmpty
            ? 'Tambahkan event terlebih dahulu di menu Event.'
            : 'Tambahkan peserta di tab Peserta.',
      );
    }

    final cs = context.cs;
    final terisi = _pendaftar.length;
    final kuota = _kuota;
    final penuh = _eventId != null && terisi >= kuota;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDropdown<int>(
                label: 'Event',
                hint: 'Pilih event',
                icon: Icons.event_outlined,
                value: _eventId,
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
              if (_eventId != null) ...[
                const SizedBox(height: 14),
                LabeledProgress(
                  label: 'Kuota terisi',
                  trailing: '$terisi / $kuota${penuh ? ' (Penuh)' : ''}',
                  value: ratio(terisi, kuota),
                  color: penuh ? cs.secondary : cs.primary,
                ),
              ],
              const SizedBox(height: 14),
              AppDropdown<int>(
                label: 'Peserta',
                hint: 'Pilih peserta',
                icon: Icons.person_outline,
                value: _pesertaId,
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
              const SizedBox(height: 16),
              FullWidthButton(
                label: 'Daftarkan',
                icon: Icons.how_to_reg_outlined,
                onPressed: _daftar,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionTitle(
          'Daftar Pendaftar',
          trailing: _eventId == null ? null : '$terisi orang',
        ),
        const SizedBox(height: 6),
        if (_eventId == null)
          const EmptyState(
            icon: Icons.touch_app_outlined,
            title: 'Pilih event',
            message: 'Pilih event untuk melihat daftar pendaftarnya.',
          )
        else if (_pendaftar.isEmpty)
          const EmptyState(
            icon: Icons.inbox_outlined,
            title: 'Belum ada pendaftar',
          )
        else
          for (final r in _pendaftar) _pendaftarTile(r),
      ],
    );
  }
}

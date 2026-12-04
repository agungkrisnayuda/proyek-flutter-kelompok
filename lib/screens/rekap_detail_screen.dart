import 'package:flutter/material.dart';
import '../models/presensi.dart';
import '../services/presensi_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'presensi_widgets.dart';

enum _DetailFilter { semua, hadir, belum }

class RekapDetailScreen extends StatefulWidget {
  final RekapEvent rekap;

  const RekapDetailScreen({super.key, required this.rekap});

  @override
  State<RekapDetailScreen> createState() => _RekapDetailScreenState();
}

class _RekapDetailScreenState extends State<RekapDetailScreen> {
  List<PesertaPresensi> _peserta = [];
  String _keyword = '';
  _DetailFilter _filter = _DetailFilter.semua;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await PresensiService.getPesertaByEvent(
      widget.rekap.event.id!,
      keyword: _keyword,
    );
    if (!mounted) return;
    setState(() {
      _peserta = data;
      _loading = false;
    });
  }

  List<PesertaPresensi> get _filtered {
    switch (_filter) {
      case _DetailFilter.semua:
        return _peserta;
      case _DetailFilter.hadir:
        return _peserta.where((p) => p.hadir).toList();
      case _DetailFilter.belum:
        return _peserta.where((p) => !p.hadir).toList();
    }
  }

  String _emptyMessage() {
    if (widget.rekap.totalPendaftar == 0) {
      return 'Belum ada pendaftar di event ini';
    }
    if (_keyword.trim().isNotEmpty) return 'Peserta tidak ditemukan';
    if (_filter == _DetailFilter.hadir) {
      return 'Belum ada peserta yang hadir';
    }
    if (_filter == _DetailFilter.belum) {
      return 'Semua pendaftar hadir pada event ini';
    }
    return 'Belum ada pendaftar';
  }

  Widget _pesertaTile(PesertaPresensi p) {
    final tt = context.tt;
    return AppCard(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          InitialAvatar(name: p.nama, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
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
          const SizedBox(width: 8),
          StatusPill(
            label: p.hadir ? 'Hadir' : 'Belum Hadir',
            tone: p.hadir ? PillTone.success : PillTone.neutral,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.rekap.event;
    final items = _filtered;
    final tt = context.tt;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Rekap Kehadiran')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(e.nama, style: tt.titleMedium)),
                    const SizedBox(width: 8),
                    EventStatusBadge(isSelesai: e.isSelesai),
                  ],
                ),
                const SizedBox(height: 8),
                MetaItem(
                  icon: Icons.calendar_month_outlined,
                  text: '${e.tanggalTampil}, ${e.jam}',
                ),
                const SizedBox(height: 3),
                MetaItem(icon: Icons.place_outlined, text: e.lokasi),
                const SizedBox(height: 16),
                KehadiranProgress(
                  hadir: widget.rekap.totalHadir,
                  pendaftar: widget.rekap.totalPendaftar,
                ),
                const SizedBox(height: 10),
                Text(
                  'Belum hadir: ${widget.rekap.belumHadir}, '
                  'Kuota: ${widget.rekap.totalPendaftar}/${e.kuota}',
                  style: tt.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SearchField(
            hintText: 'Cari nama atau NIM peserta',
            onChanged: (v) {
              _keyword = v;
              _load();
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: StatusFilterRow<_DetailFilter>(
              selected: _filter,
              options: const [
                (value: _DetailFilter.semua, label: 'Semua'),
                (value: _DetailFilter.hadir, label: 'Hadir'),
                (value: _DetailFilter.belum, label: 'Belum Hadir'),
              ],
              onSelected: (val) => setState(() => _filter = val),
            ),
          ),
          const SizedBox(height: 8),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty)
            EmptyState(
              icon: Icons.groups_outlined,
              title: _emptyMessage(),
            )
          else
            for (final p in items) _pesertaTile(p),
        ],
      ),
    );
  }
}

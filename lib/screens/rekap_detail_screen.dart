import 'package:flutter/material.dart';
import '../models/presensi.dart';
import '../services/presensi_service.dart';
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

  @override
  Widget build(BuildContext context) {
    final e = widget.rekap.event;
    final items = _filtered;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Rekap Kehadiran')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.nama,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      EventStatusBadge(isSelesai: e.isSelesai),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${e.tanggalTampil} • ${e.jam} • ${e.lokasi}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  KehadiranProgress(
                    hadir: widget.rekap.totalHadir,
                    pendaftar: widget.rekap.totalPendaftar,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Belum hadir: ${widget.rekap.belumHadir} • '
                    'Kuota: ${widget.rekap.totalPendaftar}/${e.kuota}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: SearchField(
              hintText: 'Cari nama atau NIM peserta',
              onChanged: (v) {
                _keyword = v;
                _load();
              },
            ),
          ),
          StatusFilterRow<_DetailFilter>(
            selected: _filter,
            options: const [
              (value: _DetailFilter.semua, label: 'Semua'),
              (value: _DetailFilter.hadir, label: 'Hadir'),
              (value: _DetailFilter.belum, label: 'Belum Hadir'),
            ],
            onSelected: (val) => setState(() => _filter = val),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _emptyMessage(),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final p = items[i];
                          final inisial = p.nama.trim().isNotEmpty
                              ? p.nama.trim()[0].toUpperCase()
                              : '?';
                          return ListTile(
                            leading: CircleAvatar(child: Text(inisial)),
                            title: Text(p.nama),
                            subtitle: Text('${p.nim} • ${p.prodi}'),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: p.hadir
                                    ? Colors.green.shade100
                                    : scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                p.hadir ? 'Hadir' : 'Belum Hadir',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: p.hadir
                                          ? Colors.green.shade900
                                          : scheme.onSurfaceVariant,
                                    ),
                              ),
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

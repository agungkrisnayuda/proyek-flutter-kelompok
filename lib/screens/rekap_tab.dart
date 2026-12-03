import 'package:flutter/material.dart';
import '../models/presensi.dart';
import '../services/presensi_service.dart';
import 'presensi_widgets.dart';
import 'rekap_detail_screen.dart';

enum _FilterEvent { semua, akanDatang, selesai }

class RekapTab extends StatefulWidget {
  const RekapTab({super.key});

  @override
  State<RekapTab> createState() => _RekapTabState();
}

class _RekapTabState extends State<RekapTab> {
  List<RekapEvent> _data = [];
  String _keyword = '';
  _FilterEvent _filter = _FilterEvent.semua;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await PresensiService.getRekapEvents(keyword: _keyword);
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
    });
  }

  Future<void> _openDetail(RekapEvent rekap) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => RekapDetailScreen(rekap: rekap)),
    );
    _load();
  }

  List<RekapEvent> get _filteredData {
    switch (_filter) {
      case _FilterEvent.semua:
        return _data;
      case _FilterEvent.akanDatang:
        return _data.where((r) => !r.event.isSelesai).toList();
      case _FilterEvent.selesai:
        return _data.where((r) => r.event.isSelesai).toList().reversed.toList();
    }
  }

  String _emptyMessage() {
    if (_keyword.trim().isNotEmpty) return 'Event tidak ditemukan';
    switch (_filter) {
      case _FilterEvent.semua:
        return 'Belum ada data event';
      case _FilterEvent.akanDatang:
        return 'Belum ada event yang akan datang';
      case _FilterEvent.selesai:
        return 'Belum ada event yang selesai';
    }
  }

  @override
  Widget build(BuildContext context) {
    final akanDatangCount = _data.where((r) => !r.event.isSelesai).length;
    final selesaiCount = _data.where((r) => r.event.isSelesai).length;
    final items = _filteredData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: SearchField(
            hintText: 'Cari nama atau lokasi event',
            onChanged: (v) {
              _keyword = v;
              _load();
            },
          ),
        ),
        StatusFilterRow<_FilterEvent>(
          selected: _filter,
          options: [
            (value: _FilterEvent.semua, label: 'Semua (${_data.length})'),
            (
              value: _FilterEvent.akanDatang,
              label: 'Akan Datang ($akanDatangCount)',
            ),
            (value: _FilterEvent.selesai, label: 'Selesai ($selesaiCount)'),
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
                        final r = items[i];
                        final e = r.event;
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _openDetail(r),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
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
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      EventStatusBadge(isSelesai: e.isSelesai),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${e.tanggalTampil} • ${e.jam} • ${e.lokasi}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  KehadiranProgress(
                                    hadir: r.totalHadir,
                                    pendaftar: r.totalPendaftar,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Belum hadir: ${r.belumHadir} • '
                                        'Kuota: ${r.totalPendaftar}/${e.kuota}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      const Icon(Icons.chevron_right, size: 18),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

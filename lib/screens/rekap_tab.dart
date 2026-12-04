import 'package:flutter/material.dart';
import '../models/presensi.dart';
import '../services/presensi_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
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
    final tt = context.tt;
    final akanDatangCount = _data.where((r) => !r.event.isSelesai).length;
    final selesaiCount = _data.where((r) => r.event.isSelesai).length;
    final items = _filteredData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: SearchField(
            hintText: 'Cari nama atau lokasi event',
            onChanged: (v) {
              _keyword = v;
              _load();
            },
          ),
        ),
        SizedBox(
          height: 40,
          child: StatusFilterRow<_FilterEvent>(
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
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? EmptyState(
                      icon: Icons.fact_check_outlined,
                      title: _emptyMessage(),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 4, bottom: 24),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final r = items[i];
                        final e = r.event;
                        return AppCard(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 5,
                          ),
                          padding: const EdgeInsets.all(16),
                          onTap: () => _openDetail(r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      e.nama,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.titleMedium,
                                    ),
                                  ),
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
                              MetaItem(
                                icon: Icons.place_outlined,
                                text: e.lokasi,
                              ),
                              const SizedBox(height: 14),
                              KehadiranProgress(
                                hadir: r.totalHadir,
                                pendaftar: r.totalPendaftar,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Belum hadir: ${r.belumHadir}, '
                                      'Kuota: ${r.totalPendaftar}/${e.kuota}',
                                      style: tt.bodySmall,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 20,
                                    color: context.cs.onSurfaceVariant,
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
    );
  }
}

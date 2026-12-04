import 'package:flutter/material.dart';
import '../models/presensi.dart';
import '../services/presensi_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'presensi_widgets.dart';

enum _FilterHadir { semua, hadir, belum }

class PresensiTab extends StatefulWidget {
  const PresensiTab({super.key});

  @override
  State<PresensiTab> createState() => _PresensiTabState();
}

class _PresensiTabState extends State<PresensiTab> {
  final _searchC = TextEditingController();
  List<RekapEvent> _events = [];
  List<PesertaPresensi> _peserta = [];
  int? _eventId;
  String _keyword = '';
  _FilterHadir _filter = _FilterHadir.semua;
  bool _loading = true;
  bool _loadingPeserta = false;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  Future<void> _loadEvents({bool showPesertaLoading = true}) async {
    final events = await PresensiService.getRekapEvents();
    if (!mounted) return;

    int? selectedId = _eventId;
    final masihAda = events.any((r) => r.event.id == selectedId);
    if (!masihAda) {
      final akanDatang = events.where((r) => !r.event.isSelesai);
      selectedId = akanDatang.isNotEmpty
          ? akanDatang.first.event.id
          : (events.isNotEmpty ? events.first.event.id : null);
    }

    setState(() {
      _events = events;
      _eventId = selectedId;
      _loading = false;
    });

    if (selectedId != null) {
      await _loadPeserta(showLoading: showPesertaLoading);
    }
  }

  Future<void> _loadPeserta({bool showLoading = true}) async {
    if (_eventId == null) return;
    if (showLoading) setState(() => _loadingPeserta = true);

    final data = await PresensiService.getPesertaByEvent(
      _eventId!,
      keyword: _keyword,
    );
    if (!mounted) return;
    setState(() {
      _peserta = data;
      _loadingPeserta = false;
    });
  }

  Future<void> _toggleHadir(PesertaPresensi item, bool hadir) async {
    await PresensiService.setKehadiran(item.pendaftaranId, hadir);
    if (!mounted) return;
    await _loadEvents(showPesertaLoading: false);
  }

  RekapEvent? get _selectedRekap {
    for (final r in _events) {
      if (r.event.id == _eventId) return r;
    }
    return null;
  }

  List<PesertaPresensi> get _filteredPeserta {
    switch (_filter) {
      case _FilterHadir.semua:
        return _peserta;
      case _FilterHadir.hadir:
        return _peserta.where((p) => p.hadir).toList();
      case _FilterHadir.belum:
        return _peserta.where((p) => !p.hadir).toList();
    }
  }

  String _emptyMessage(RekapEvent selected) {
    if (selected.totalPendaftar == 0) {
      return 'Belum ada peserta yang terdaftar pada event ini.';
    }
    if (_keyword.trim().isNotEmpty) {
      return 'Peserta tidak ditemukan';
    }
    if (_filter == _FilterHadir.hadir) {
      return 'Belum ada peserta yang ditandai hadir';
    }
    if (_filter == _FilterHadir.belum) {
      return 'Semua peserta sudah ditandai hadir';
    }
    return 'Belum ada pendaftar';
  }

  Widget _pesertaTile(PesertaPresensi p) {
    final tt = context.tt;
    return AppCard(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: EdgeInsets.zero,
      color: p.hadir ? context.successSoft : null,
      child: CheckboxListTile(
        value: p.hadir,
        onChanged: (val) => _toggleHadir(p, val ?? false),
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
        secondary: InitialAvatar(name: p.nama, size: 44),
        title: Text(
          p.nama,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.nim, style: tt.bodySmall),
            Text(
              p.prodi,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodySmall,
            ),
            const SizedBox(height: 6),
            StatusPill(
              label: p.hadir ? 'Hadir' : 'Belum hadir',
              tone: p.hadir ? PillTone.success : PillTone.neutral,
              icon: p.hadir ? Icons.check_circle : Icons.schedule,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_events.isEmpty) {
      return const EmptyState(
        icon: Icons.event_busy_outlined,
        title: 'Belum ada event',
        message: 'Tambahkan event terlebih dahulu di menu Event.',
      );
    }

    final selected = _selectedRekap;
    final items = _filteredPeserta;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDropdown<int>(
                label: 'Pilih Event',
                hint: 'Pilih event',
                icon: Icons.event_outlined,
                value: _eventId,
                items: _events.map((r) {
                  final e = r.event;
                  final status = e.isSelesai ? 'Selesai' : 'Akan Datang';
                  return DropdownMenuItem<int>(
                    value: e.id,
                    child: Text(
                      '${e.nama} (${e.tanggalTampil}, $status)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (v) {
                  _searchC.clear();
                  setState(() {
                    _eventId = v;
                    _keyword = '';
                    _filter = _FilterHadir.semua;
                  });
                  _loadPeserta();
                },
              ),
              if (selected != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    EventStatusBadge(isSelesai: selected.event.isSelesai),
                    const SizedBox(width: 12),
                    Flexible(
                      child: MetaItem(
                        icon: Icons.schedule_outlined,
                        text: selected.event.jam,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: MetaItem(
                        icon: Icons.place_outlined,
                        text: selected.event.lokasi,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                KehadiranProgress(
                  hadir: selected.totalHadir,
                  pendaftar: selected.totalPendaftar,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SearchField(
          controller: _searchC,
          hintText: 'Cari nama atau NIM peserta',
          onChanged: (v) {
            _keyword = v;
            _loadPeserta(showLoading: false);
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: StatusFilterRow<_FilterHadir>(
            selected: _filter,
            options: const [
              (value: _FilterHadir.semua, label: 'Semua'),
              (value: _FilterHadir.hadir, label: 'Hadir'),
              (value: _FilterHadir.belum, label: 'Belum Hadir'),
            ],
            onSelected: (val) => setState(() => _filter = val),
          ),
        ),
        const SizedBox(height: 8),
        if (_loadingPeserta)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (selected == null)
          const EmptyState(
            icon: Icons.touch_app_outlined,
            title: 'Pilih event untuk presensi',
          )
        else if (items.isEmpty)
          EmptyState(
            icon: Icons.groups_outlined,
            title: _emptyMessage(selected),
          )
        else
          for (final p in items) _pesertaTile(p),
      ],
    );
  }
}

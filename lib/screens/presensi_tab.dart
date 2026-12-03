import 'package:flutter/material.dart';
import '../models/presensi.dart';
import '../services/presensi_service.dart';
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

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_events.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Belum ada event. Tambahkan event terlebih dahulu.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final selected = _selectedRekap;
    final items = _filteredPeserta;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Pilih Event',
              border: OutlineInputBorder(),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                value: _eventId,
                hint: const Text('Pilih event'),
                items: _events.map((r) {
                  final e = r.event;
                  final status = e.isSelesai ? 'Selesai' : 'Akan Datang';
                  return DropdownMenuItem<int>(
                    value: e.id,
                    child: Text(
                      '${e.nama} (${e.tanggalTampil} • $status)',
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
            ),
          ),
        ),
        if (selected != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                EventStatusBadge(isSelesai: selected.event.isSelesai),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${selected.event.jam} • ${selected.event.lokasi}',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: KehadiranProgress(
              hadir: selected.totalHadir,
              pendaftar: selected.totalPendaftar,
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: SearchField(
            controller: _searchC,
            hintText: 'Cari nama atau NIM peserta',
            onChanged: (v) {
              _keyword = v;
              _loadPeserta(showLoading: false);
            },
          ),
        ),
        StatusFilterRow<_FilterHadir>(
          selected: _filter,
          options: const [
            (value: _FilterHadir.semua, label: 'Semua'),
            (value: _FilterHadir.hadir, label: 'Hadir'),
            (value: _FilterHadir.belum, label: 'Belum Hadir'),
          ],
          onSelected: (val) => setState(() => _filter = val),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: _loadingPeserta
              ? const Center(child: CircularProgressIndicator())
              : selected == null
                  ? const Center(child: Text('Pilih event untuk presensi'))
                  : items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _emptyMessage(selected),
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
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              child: CheckboxListTile(
                                value: p.hadir,
                                onChanged: (val) =>
                                    _toggleHadir(p, val ?? false),
                                secondary: CircleAvatar(child: Text(inisial)),
                                title: Text(p.nama),
                                subtitle: Text(
                                  '${p.nim} • ${p.prodi}\n'
                                  'Status: ${p.hadir ? 'Hadir' : 'Belum hadir'}',
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}

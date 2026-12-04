import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'event_form_screen.dart';
import 'presensi_widgets.dart';

/// Modul Data Event: daftar event (Akan Datang / Selesai), cari, tambah,
/// ubah, dan hapus.
class EventScreen extends StatefulWidget {
  const EventScreen({super.key});

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  List<Event> _data = [];
  String _keyword = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await EventService.getAll(keyword: _keyword);
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
    });
  }

  Future<void> _openForm([Event? e]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EventFormScreen(event: e)),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(Event e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus event?'),
        content: Text('Event "${e.nama}" akan dihapus.'),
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

    final error = await EventService.hapus(e.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Event dihapus')),
    );
    if (error == null) _load();
  }

  Widget _buildList(List<Event> items, String kosong, IconData ikon) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (items.isEmpty) {
      return EmptyState(
        icon: _keyword.trim().isNotEmpty ? Icons.search_off : ikon,
        title: kosong,
        message: _keyword.trim().isEmpty
            ? 'Tambahkan event dengan tombol di bawah.'
            : null,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 96),
      itemCount: items.length,
      itemBuilder: (context, i) => _EventCard(
        event: items[i],
        onEdit: () => _openForm(items[i]),
        onDelete: () => _delete(items[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final akanDatang = _data.where((e) => !e.isSelesai).toList();
    // Event yang paling baru selesai ditampilkan paling atas.
    final selesai = _data.where((e) => e.isSelesai).toList().reversed.toList();
    final adaCari = _keyword.trim().isNotEmpty;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Data Event'),
          bottom: AppTabBar(
            labels: [
              'Akan Datang (${akanDatang.length})',
              'Selesai (${selesai.length})',
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Tambah'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchField(
                hintText: 'Cari nama atau lokasi event',
                onChanged: (v) {
                  _keyword = v;
                  _load();
                },
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildList(
                    akanDatang,
                    adaCari
                        ? 'Event tidak ditemukan'
                        : 'Belum ada event yang akan datang',
                    Icons.event_available_outlined,
                  ),
                  _buildList(
                    selesai,
                    adaCari
                        ? 'Event tidak ditemukan'
                        : 'Belum ada event yang selesai',
                    Icons.history,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EventCard({
    required this.event,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final e = event;

    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DateBlock(date: e.tanggal, selesai: e.isSelesai),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium,
                ),
                const SizedBox(height: 6),
                MetaItem(icon: Icons.schedule_outlined, text: e.jam),
                const SizedBox(height: 3),
                MetaItem(icon: Icons.place_outlined, text: e.lokasi),
                const SizedBox(height: 12),
                LabeledProgress(
                  label: 'Terdaftar',
                  trailing: '${e.terdaftar}/${e.kuota}',
                  value: ratio(e.terdaftar, e.kuota),
                  color: e.penuh ? cs.secondary : cs.primary,
                ),
                if (e.penuh) ...[
                  const SizedBox(height: 8),
                  const StatusPill(
                    label: 'Penuh',
                    tone: PillTone.warning,
                    icon: Icons.group,
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opsi',
            icon: Icon(Icons.more_vert, color: cs.onSurfaceVariant),
            onSelected: (v) {
              if (v == 'ubah') {
                onEdit();
              } else {
                onDelete();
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
  }
}

class _DateBlock extends StatelessWidget {
  final DateTime date;
  final bool selesai;

  const _DateBlock({required this.date, required this.selesai});

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final fg = selesai ? cs.onSurfaceVariant : cs.onPrimaryContainer;
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: selesai ? cs.surfaceContainerHighest : cs.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${date.day}',
            style: tt.titleLarge?.copyWith(color: fg, height: 1.1),
          ),
          Text(
            kBulanPendek[date.month - 1],
            style: tt.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${date.year}',
            style: tt.labelSmall?.copyWith(color: fg, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

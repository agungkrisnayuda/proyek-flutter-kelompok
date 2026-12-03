import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import 'event_form_screen.dart';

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

  Widget _buildList(List<Event> items, String kosong) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (items.isEmpty) return Center(child: Text(kosong));
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final e = items[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(e.nama),
            subtitle: Text(
              '${e.tanggalTampil} • ${e.jam}\n'
              '${e.lokasi}\n'
              'Terdaftar: ${e.terdaftar}/${e.kuota}'
              '${e.penuh ? ' (Penuh)' : ''}',
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _openForm(e),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _delete(e),
                ),
              ],
            ),
          ),
        );
      },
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
          bottom: TabBar(
            tabs: [
              Tab(text: 'Akan Datang (${akanDatang.length})'),
              Tab(text: 'Selesai (${selesai.length})'),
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
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari nama atau lokasi event',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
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
                  ),
                  _buildList(
                    selesai,
                    adaCari
                        ? 'Event tidak ditemukan'
                        : 'Belum ada event yang selesai',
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

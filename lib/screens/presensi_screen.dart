import 'package:flutter/material.dart';
import 'presensi_tab.dart';
import 'rekap_tab.dart';

/// Modul Presensi dan Rekap: menandai peserta hadir saat event dengan Checkbox
/// dan menampilkan rekap jumlah hadir dibanding jumlah pendaftar per event.
class PresensiScreen extends StatelessWidget {
  const PresensiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Presensi & Rekap'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Presensi'),
              Tab(text: 'Rekap'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PresensiTab(),
            RekapTab(),
          ],
        ),
      ),
    );
  }
}

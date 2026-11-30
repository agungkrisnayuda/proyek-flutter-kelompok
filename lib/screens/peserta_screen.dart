import 'package:flutter/material.dart';
import 'pendaftaran_tab.dart';
import 'peserta_tab.dart';

class PesertaScreen extends StatefulWidget {
  const PesertaScreen({super.key});

  @override
  State<PesertaScreen> createState() => _PesertaScreenState();
}

class _PesertaScreenState extends State<PesertaScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [const PesertaTab(), const PendaftaranTab()];
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'Data Peserta' : 'Pendaftaran Event'),
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'Peserta'),
          NavigationDestination(icon: Icon(Icons.how_to_reg), label: 'Pendaftaran'),
        ],
      ),
    );
  }
}
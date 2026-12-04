import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import '../widgets/app_widgets.dart';

class EventFormScreen extends StatefulWidget {
  final Event? event; // null = tambah, ada isi = edit
  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaC;
  late final TextEditingController _lokasiC;
  late final TextEditingController _kuotaC;
  late final TextEditingController _tanggalC;
  late final TextEditingController _jamC;
  DateTime? _tanggal;
  bool _saving = false;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _namaC = TextEditingController(text: e?.nama);
    _lokasiC = TextEditingController(text: e?.lokasi);
    _kuotaC = TextEditingController(text: e?.kuota.toString());
    _tanggal = e?.tanggal;
    _tanggalC = TextEditingController(text: e?.tanggalTampil);
    _jamC = TextEditingController(text: e?.jam);
  }

  @override
  void dispose() {
    _namaC.dispose();
    _lokasiC.dispose();
    _kuotaC.dispose();
    _tanggalC.dispose();
    _jamC.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _tanggal = picked;
      _tanggalC.text = Event.formatTanggalTampil(picked);
    });
  }

  Future<void> _pilihJam() async {
    TimeOfDay initial = TimeOfDay.now();
    final parts = _jamC.text.split(':');
    if (parts.length == 2) {
      initial = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? initial.hour,
        minute: int.tryParse(parts[1]) ?? initial.minute,
      );
    }
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      _jamC.text = '${picked.hour.toString().padLeft(2, '0')}:'
          '${picked.minute.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final e = Event(
      id: widget.event?.id,
      nama: _namaC.text.trim(),
      tanggal: _tanggal!,
      jam: _jamC.text.trim(),
      lokasi: _lokasiC.text.trim(),
      kuota: int.parse(_kuotaC.text.trim()),
    );
    final error =
        _isEdit ? await EventService.ubah(e) : await EventService.tambah(e);

    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context, true);
  }

  String? _wajib(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  String? _validasiKuota(String? v) {
    if (v == null || v.trim().isEmpty) return 'Kuota wajib diisi';
    final n = int.tryParse(v.trim());
    if (n == null) return 'Kuota harus berupa angka';
    if (n <= 0) return 'Kuota harus lebih dari 0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Event' : 'Tambah Event')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _namaC,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama Event',
                        prefixIcon: Icon(Icons.celebration_outlined),
                      ),
                      validator: (v) => _wajib(v, 'Nama event'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _tanggalC,
                      readOnly: true,
                      onTap: _pilihTanggal,
                      decoration: const InputDecoration(
                        labelText: 'Tanggal',
                        prefixIcon: Icon(Icons.calendar_month_outlined),
                        suffixIcon: Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                      validator: (v) => _wajib(v, 'Tanggal'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _jamC,
                      readOnly: true,
                      onTap: _pilihJam,
                      decoration: const InputDecoration(
                        labelText: 'Jam',
                        prefixIcon: Icon(Icons.schedule_outlined),
                        suffixIcon: Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                      validator: (v) => _wajib(v, 'Jam'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _lokasiC,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      validator: (v) => _wajib(v, 'Lokasi'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _kuotaC,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Kuota',
                        prefixIcon: Icon(Icons.groups_outlined),
                      ),
                      validator: _validasiKuota,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FullWidthButton(
                label: _isEdit ? 'Simpan Perubahan' : 'Simpan',
                loading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

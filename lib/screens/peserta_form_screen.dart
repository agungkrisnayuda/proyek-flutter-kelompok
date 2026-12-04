import 'package:flutter/material.dart';
import '../models/peserta.dart';
import '../services/peserta_service.dart';
import '../widgets/app_widgets.dart';

class PesertaFormScreen extends StatefulWidget {
  final Peserta? peserta; // null = tambah, ada isi = edit
  const PesertaFormScreen({super.key, this.peserta});

  @override
  State<PesertaFormScreen> createState() => _PesertaFormScreenState();
}

class _PesertaFormScreenState extends State<PesertaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nimC;
  late final TextEditingController _namaC;
  late final TextEditingController _prodiC;
  bool _saving = false;

  bool get _isEdit => widget.peserta != null;

  @override
  void initState() {
    super.initState();
    _nimC = TextEditingController(text: widget.peserta?.nim);
    _namaC = TextEditingController(text: widget.peserta?.nama);
    _prodiC = TextEditingController(text: widget.peserta?.prodi);
  }

  @override
  void dispose() {
    _nimC.dispose();
    _namaC.dispose();
    _prodiC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final p = Peserta(
      id: widget.peserta?.id,
      nim: _nimC.text.trim(),
      nama: _namaC.text.trim(),
      prodi: _prodiC.text.trim(),
    );
    final error =
        _isEdit ? await PesertaService.ubah(p) : await PesertaService.tambah(p);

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

  String? _validasiNim(String? v) {
    if (v == null || v.trim().isEmpty) return 'NIM wajib diisi';
    if (!RegExp(r'^\d+$').hasMatch(v.trim())) return 'NIM harus berupa angka';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Peserta' : 'Tambah Peserta')),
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
                      controller: _nimC,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'NIM',
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      validator: _validasiNim,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _namaC,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => _wajib(v, 'Nama'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _prodiC,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Program Studi',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      validator: (v) => _wajib(v, 'Prodi'),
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

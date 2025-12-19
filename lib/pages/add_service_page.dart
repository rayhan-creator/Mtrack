import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddServicePage extends StatefulWidget {
  const AddServicePage({super.key});

  @override
  State<AddServicePage> createState() => _AddServicePageState();
}

class _AddServicePageState extends State<AddServicePage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _jenisGadgetController = TextEditingController();
  final _merkGadgetController = TextEditingController();
  final _kerusakanController = TextEditingController();
  final _namaCustomerController = TextEditingController();
  final _noTeleponController = TextEditingController();

  Future<void> _submitService() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;

      await Supabase.instance.client.from('servis').insert({
        'user_id': userId,
        'jenis_gadget': _jenisGadgetController.text,
        'merk_gadget': _merkGadgetController.text,
        'kerusakan': _kerusakanController.text,
        'nama_customer': _namaCustomerController.text,
        'no_telepon': _noTeleponController.text,
        'status': 'Dalam Antrian',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan servis berhasil dikirim!'),
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
          ),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Laporan Servis Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaCustomerController,
                decoration: const InputDecoration(
                  labelText: 'Nama Anda',
                ),
                validator:  (val) => val!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _noTeleponController,
                decoration: const InputDecoration(
                  labelText: 'Nomor Telepon',
                ),
                validator: (val) => val!.isEmpty ? 'Nomor telepon tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _jenisGadgetController,
                decoration: const InputDecoration(
                  labelText: 'Jenis Gadget (Contoh: HP, Laptop)',
                ),
                validator: (val) => val!.isEmpty ? 'Jenis gadget tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _merkGadgetController,
                decoration: const InputDecoration(
                  labelText: 'Merk Gadget (Contoh: Samsung, Dell)',
                ),
                validator: (val) => val!.isEmpty ? 'Merk tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _kerusakanController,
                decoration: const InputDecoration(
                  labelText: 'Jelaskan Kerusakannya',
                ),
                maxLines: 3,
                validator: (val) => val!.isEmpty ? 'Deskripsi kerusakan tidak boleh kosong' : null,
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isLoading ? null : _submitService, 
                child: Text(_isLoading ? 'Mengirim...' : 'Kirim Laporan'),
              ),
            ],
          ),
        ),
      )
    );
  }
}
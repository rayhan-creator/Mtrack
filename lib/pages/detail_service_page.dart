import 'package:flutter/material.dart';
import 'package:mtrack_app/models/user_api_model.dart';
import 'package:mtrack_app/service/api_service.dart';
import 'package:mtrack_app/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailServicePage extends StatefulWidget {
  final Map<String, dynamic> serviceData;

  const DetailServicePage({super.key, required this.serviceData});

  @override
  State<DetailServicePage> createState() => _DetailServicePageState();
}

class _DetailServicePageState extends State<DetailServicePage> {
  UserApiModel? _teknisi;
  bool _isLoadingTeknisi = false;

  @override
  void initState() {
    super.initState();
    _loadTeknisiInfo();
  }

  Future<void> _loadTeknisiInfo() async {
    final idTeknisi = widget.serviceData['id_teknisi_bertugas'];
    if (idTeknisi != null) {
      setState(() => _isLoadingTeknisi = true);
      final teknisi = await ApiService().fetchTeknisiById(idTeknisi);
      if (mounted) {
        setState(() {
          _teknisi = teknisi;
          _isLoadingTeknisi = false;
        });
      }
    }
  }

  Future<void> _assignTeknisi() async {
    try {
      final listTeknisi = await ApiService().fetchTeknisi();
      
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        builder: (context) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Pilih Teknisi Bertugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: listTeknisi.length,
                  itemBuilder: (context, index) {
                    final t = listTeknisi[index];
                    return ListTile(
                      leading: CircleAvatar(backgroundImage: NetworkImage(t.image)),
                      title: Text(t.fullName),
                      subtitle: Text(t.specialization),
                      onTap: () async {
                        await Supabase.instance.client
                            .from('servis')
                            .update({'id_teknisi_bertugas': t.id})
                            .eq('id', widget.serviceData['id']);
                        
                        Navigator.pop(context);
                        
                        setState(() {
                          widget.serviceData['id_teknisi_bertugas'] = t.id;
                          _teknisi = t;
                        });
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(content: Text('${t.fullName} ditugaskan!')),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat data teknisi')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.serviceData['status'] ?? 'Unknown';

    // --- LOGIC WARNA YANG BENAR ---
    Color statusColor;
    Color statusBgColor;

    if (status == 'Dalam Antrian') {
      statusColor = accentColor; // Orange MFlash
      statusBgColor = accentColor.withOpacity(0.1);
    } else if (status == 'Sedang Diperbaiki') {
      statusColor = Colors.blue;
      statusBgColor = Colors.blue.withOpacity(0.1);
    } else if (status == 'Selesai') {
      statusColor = Colors.green;
      statusBgColor = Colors.green.withOpacity(0.1);
    } else {
      statusColor = Colors.grey;
      statusBgColor = Colors.grey.withOpacity(0.1);
    }
    // --- SAMPAI SINI ---

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Servis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: statusBgColor, // Pake warna dinamis
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor), // Pake warna dinamis
              ),
              child: Column(
                children: [
                  Text(status.toUpperCase(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: statusColor)),
                  const SizedBox(height: 4),
                  Text('Status Pengerjaan', style: TextStyle(color: statusColor.withOpacity(0.8))),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Teknisi Bertugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildTeknisiCard(),
            const SizedBox(height: 24),
            const Text('Informasi Perangkat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            _buildRow('Gadget', '${widget.serviceData['jenis_gadget']} - ${widget.serviceData['merk_gadget']}'),
            _buildRow('Kerusakan', widget.serviceData['kerusakan']),
            const SizedBox(height: 24),
            const Text('Pelanggan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            _buildRow('Nama', widget.serviceData['nama_customer']),
            _buildRow('No. Telp', widget.serviceData['no_telepon']),
          ],
        ),
      ),
    );
  }

  Widget _buildTeknisiCard() {
    if (_isLoadingTeknisi) return const Center(child: CircularProgressIndicator());
    if (_teknisi == null) {
      return InkWell(
        onTap: _assignTeknisi,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: Colors.grey.shade200, child: const Icon(Icons.person_add, color: Colors.grey)),
              const SizedBox(width: 16),
              const Text('Belum ada teknisi. Ketuk untuk menunjuk.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage(_teknisi!.image),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_teknisi!.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text(_teknisi!.specialization, style: const TextStyle(color: Colors.blue)),
            ],
          ),
          const Spacer(),
          IconButton(onPressed: _assignTeknisi, icon: const Icon(Icons.edit, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

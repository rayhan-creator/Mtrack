import 'package:flutter/material.dart';
import 'package:mtrack_app/pages/add_service_page.dart';
import 'package:mtrack_app/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mtrack_app/pages/detail_service_page.dart';
import 'package:mtrack_app/widgets/drawer_widget.dart';

final supabase = Supabase.instance.client;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> _serviceList = [];
  bool _isLoading = true;
  
  RealtimeChannel? _myChannel;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _setupRealtime();
  }

  @override
  void dispose() {
    if (_myChannel != null) {
      supabase.removeChannel(_myChannel!);
    }
    super.dispose();
  }

  Future<void> _fetchData() async {
    try {
      final response = await supabase
          .from('servis')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        _serviceList = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _setupRealtime() {
    _myChannel = supabase.channel('public:servis');
    _myChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'servis',
      callback: (payload) {
        print('Database berubah! Reloading data...');
        _fetchData();
      },
    ).subscribe();
  }

Future<void> _deleteService(int id) async {
  setState(() {
    _serviceList.removeWhere((item) => item['id'] == id);
  });

  try {
    await supabase.from('servis').delete().eq('id', id);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil dihapus')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus data, cek koneksi')),
      );
    _fetchData();
  }
}

Future<void> _updateStatus(int id, String currentStatus) async {
  String? newStatus = await showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Ubah Status Servis'),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, 'Dalam Antrian'),
          child: const Text('Dalam Antrian'),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, 'Sedang Diperbaiki'),
          child: const Text('Sedang Diperbaiki'),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, 'Selesai'),
          child: const Text('Selesai'),
        ),
      ],
    ),
  );

  if (newStatus != null && newStatus != currentStatus) {
    setState(() {
      final index = _serviceList.indexWhere((element) => element['id'] == id);
      if (index != -1) {
        final updatedItem = Map<String, dynamic>.from(_serviceList[index]);
        updatedItem['status'] = newStatus;
        _serviceList[index] = updatedItem;
      }
    });

    try {
      await supabase.from('servis').update({'status': newStatus}).eq('id', id);
    } catch (e) {
      _fetchData();
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Servis')),
      drawer: const MtrackDrawer(),
      
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _serviceList.isEmpty
              ? const Center(child: Text('Belum ada data.'))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: _serviceList.length,
                  itemBuilder: (context, index) {
                    final service = _serviceList[index];
                    final status = service['status'] ?? 'Unknown';

                    Color statusColor = Colors.orange;
                    if (status == 'Sedang Diperbaiki') statusColor = Colors.blue;
                    if (status == 'Selesai') statusColor = Colors.green;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  DetailServicePage(serviceData: service),
                            ),
                          );
                        },
                        onLongPress: () {
                          showModalBottomSheet(
                            context: context,
                            builder: (context) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.edit),
                                  title: const Text('Ubah Status'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _updateStatus(service['id'], status);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.delete, color: Colors.red),
                                  title: const Text('Hapus Data', style: TextStyle(color: Colors.red)),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _deleteService(service['id']);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '#${service['id']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: statusColor),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${service['jenis_gadget']} - ${service['merk_gadget']}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                service['kerusakan'] ?? '-',
                                style: TextStyle(color: Colors.grey[600]),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddServicePage()),
          );
          if (result == true) {
            _fetchData();
          }
        },
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Laporan Baru'),
        backgroundColor: accentColor,
        elevation: 4,
      ),
    );
  }
}
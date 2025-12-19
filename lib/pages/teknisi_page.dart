import 'package:flutter/material.dart';
import 'package:mtrack_app/models/user_api_model.dart';
import 'package:mtrack_app/service/api_service.dart';
import 'package:mtrack_app/widgets/drawer_widget.dart';

class TeknisiPage extends StatefulWidget {
  const TeknisiPage({super.key});

  @override
  State<TeknisiPage> createState() => _TeknisiPageState();
}

class _TeknisiPageState extends State<TeknisiPage> {
  late Future<List<UserApiModel>> _futureTeknisi;

  @override
  void initState() {
    super.initState();
    _futureTeknisi = ApiService().fetchTeknisi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tim Teknisi Ahli'),
      ),
      drawer: const MtrackDrawer(),
      
      body: FutureBuilder<List<UserApiModel>>(
        future: _futureTeknisi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada data teknisi.'));
          }
          final teknisiList = snapshot.data!;
          
          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ), 
            itemCount: teknisiList.length,
            itemBuilder: (context, index) {
              final teknisi = teknisiList[index];
              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.network(
                          teknisi.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, StackTrace) =>
                              const Icon(Icons.person, size: 50, color: Colors.grey),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              teknisi.fullName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      )
                    )
                  ],
                ),
              );
            }
          );
        }
      ),
    );
  }
}
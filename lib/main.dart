import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PerawatApp());
}

class PerawatApp extends StatelessWidget {
  const PerawatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monitoring Pasien - Perawat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const PerawatPage(),
    );
  }
}

class PerawatPage extends StatefulWidget {
  const PerawatPage({super.key});

  @override
  State<PerawatPage> createState() => _PerawatPageState();
}

class _PerawatPageState extends State<PerawatPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("pasien");
  Map<String, dynamic> pasienData = {};

  @override
  void initState() {
    super.initState();
    _listenToPasienData();
  }

  void _listenToPasienData() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        setState(() {
          pasienData = Map<String, dynamic>.from(data);
        });
      }
    });
  }

  void _resetStatus(String id, String nama) async {
    await _dbRef.child(id).update({
      'status': 0,
      'pesan': '',
      'nama': nama,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$nama telah direset ke kondisi normal ✅'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pasienKeys = pasienData.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('👩‍⚕️ Aplikasi Perawat'),
        centerTitle: true,
      ),
      body: pasienData.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pasienKeys.length,
              itemBuilder: (context, index) {
                final key = pasienKeys[index];
                final data = Map<String, dynamic>.from(pasienData[key]);
                final nama = data['nama'] ?? 'Tanpa Nama';
                final pesan = data['pesan'] ?? '';
                final status = data['status'] ?? 0;

                return Card(
                  elevation: 5,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor:
                                  status == 1 ? Colors.red : Colors.green,
                              child: Icon(
                                status == 1 ? Icons.warning : Icons.check,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                nama,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          status == 1
                              ? pesan
                              : "Pasien dalam kondisi normal",
                          style: TextStyle(
                            fontSize: 16,
                            color:
                                status == 1 ? Colors.red[700] : Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Tombol reset kalau pasien minta bantuan
                        if (status == 1)
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              onPressed: () => _resetStatus(key, nama),
                              icon: const Icon(Icons.restore),
                              label: const Text("Selesai / Reset"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                textStyle: const TextStyle(
                                    fontSize: 16, color: Colors.white),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        color: Colors.teal.shade50,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, color: Colors.teal),
            const SizedBox(width: 8),
            Text(
              'Update realtime dari Firebase',
              style: TextStyle(color: Colors.teal[700]),
            ),
          ],
        ),
      ),
    );
  }
}

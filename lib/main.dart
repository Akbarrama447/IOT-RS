import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PasienApp());
}

class PasienApp extends StatelessWidget {
  const PasienApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Pasien',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PasienPage(),
    );
  }
}

class PasienPage extends StatefulWidget {
  const PasienPage({super.key});

  @override
  State<PasienPage> createState() => _PasienPageState();
}

class _PasienPageState extends State<PasienPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("pasien");

  // Data pasien bisa ditambah sesuai jumlah pasien
  final List<Map<String, String>> pasienList = [
    {'id': 'pasien 1', 'nama': 'Pasien 1'},
    {'id': 'pasien 2', 'nama': 'Pasien 2'},
  ];

  // Simpan status lokal biar UI langsung berubah tanpa reload
  final Map<String, int> _statusMap = {};

  @override
  void initState() {
    super.initState();
    _listenToStatus();
  }

  void _listenToStatus() {
    for (var pasien in pasienList) {
      _dbRef.child(pasien['id']!).onValue.listen((event) {
        final data = event.snapshot.value as Map?;
        if (data != null) {
          setState(() {
            _statusMap[pasien['id']!] = data['status'] ?? 0;
          });
        }
      });
    }
  }

  void _toggleBantuan(String id, String nama) {
    final currentStatus = _statusMap[id] ?? 0;
    final newStatus = currentStatus == 1 ? 0 : 1;

    _dbRef.child(id).update({
      'status': newStatus,
      'pesan': newStatus == 1 ? '$nama meminta bantuan' : '',
      'nama': nama,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧑‍⚕️ Aplikasi Pasien'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pasienList.length,
        itemBuilder: (context, index) {
          final pasien = pasienList[index];
          final id = pasien['id']!;
          final nama = pasien['nama']!;
          final status = _statusMap[id] ?? 0;

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              title: Text(
                nama,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                status == 1
                    ? '$nama sedang meminta bantuan 🚨'
                    : 'Tidak ada permintaan bantuan',
                style: TextStyle(
                  color: status == 1 ? Colors.red : Colors.grey[700],
                  fontSize: 16,
                ),
              ),
              trailing: ElevatedButton.icon(
                onPressed: () => _toggleBantuan(id, nama),
                icon: Icon(
                  status == 1 ? Icons.cancel : Icons.warning,
                  color: Colors.white,
                ),
                label: Text(
                  status == 1 ? 'Batal' : 'Minta Bantuan',
                  style: const TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: status == 1 ? Colors.red : Colors.blue,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

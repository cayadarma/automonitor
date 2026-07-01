import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'add_schedule.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> schedules = [];
  // Koneksi ke folder 'schedules' di database
  final DatabaseReference _database = FirebaseDatabase.instance.ref().child('schedules');

  @override
  void initState() {
    super.initState();
    // Panggil fungsi nguping (listen) saat aplikasi pertama kali dibuka
    _listenToSchedules();
  }

  void _listenToSchedules() {
    _database.onValue.listen((event) {
      if (event.snapshot.value != null) {
        // Ambil data mentah dari Firebase
        Map<dynamic, dynamic> values = event.snapshot.value as Map<dynamic, dynamic>;
        List<Map<String, dynamic>> tempSchedules = [];
        
        values.forEach((key, value) {
          tempSchedules.add({
            "key": key, // Sangat penting buat fungsi hapus/update nanti
            "time": value["time"],
            "days": value["days"],
            "isActive": value["isActive"],
          });
        });

        setState(() {
          schedules = tempSchedules;
        });
      } else {
        setState(() {
          schedules = []; // Kosongkan list kalau database di Firebase kosong
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C1E),
        elevation: 0,
        title: const Text(
          'Jadwal Pembersih',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: schedules.isEmpty
          ? const Center(
              child: Text(
                'Tambahkan Jadwal Pembersihan',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: schedules.length,
              itemBuilder: (context, index) {
                final schedule = schedules[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Jam : ${schedule["time"]}",
                              style: TextStyle(
                                fontSize: 18,
                                color: schedule["isActive"] ? Colors.white : Colors.white54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Hari : ${schedule["days"]}",
                              style: TextStyle(
                                fontSize: 18,
                                color: schedule["isActive"] ? Colors.white : Colors.white54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              // Update status di Firebase, UI bakal otomatis ngikutin
                              _database.child(schedule["key"]).update({
                                "isActive": !schedule["isActive"]
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: schedule["isActive"] 
                                    ? Colors.green.withOpacity(0.15) 
                                    : Colors.transparent,
                                border: Border.all(
                                  color: schedule["isActive"] ? Colors.green : Colors.grey,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                schedule["isActive"] ? "Aktif" : "Nonaktif",
                                style: TextStyle(
                                  color: schedule["isActive"] ? Colors.greenAccent : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () {
                              // Hapus jadwal permanen dari database
                              _database.child(schedule["key"]).remove();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color.fromARGB(255, 120, 237, 124), Color(0xFF00BB33)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00BB33).withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            // Karena datanya udah diurus langsung ke Firebase dari halaman add_schedule,
            // kita nggak perlu nunggu kembalian data pakai 'await' lagi di sini.
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddSchedulePage()),
            );
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.add, size: 32, color: Colors.white),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../api/api_service.dart'; // Sesuaikan path import
import 'report_edit_page.dart';
import 'report_detail_page.dart';
import '../add_laporan_page.dart';

// tambahkan import untuk SharedPreferences & jsonDecode
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ReportListPage extends StatefulWidget {
  const ReportListPage({super.key});

  @override
  State<ReportListPage> createState() => ReportListPageState();
}

class ReportListPageState extends State<ReportListPage> {
  final ApiService apiService = ApiService();
  late Future<List<dynamic>> futureLaporan;

  @override
  void initState() {
    super.initState();
    futureLaporan = apiService.getAllLaporan();
  }

  void refreshData() {
    setState(() {
      futureLaporan = apiService.getAllLaporan();
    });
  }

  Future<void> _deleteLaporan(int id) async {
    try {
      // Panggil API untuk menghapus laporan
      await apiService.deleteLaporan(id.toString());
      refreshData();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Laporan berhasil dihapus")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal menghapus: $e")));
    }
  }

  //fungsi untuk navigasi ke AddLaporanPage dengan userId
  Future<void> _navigateToAddReportPage() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr == null) return;

    final user = jsonDecode(userStr);
    final userId = user['id'].toString();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddLaporanPage(userId: userId)),
    ).then((_) => refreshData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => refreshData(),
        child: FutureBuilder<List<dynamic>>(
          future: futureLaporan,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 10),
                    Text("Error: ${snapshot.error}"),
                  ],
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Belum ada laporan."));
            } else {
              List<dynamic> laporan = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: laporan.length,
                itemBuilder: (context, index) {
                  final item = laporan[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.report_problem_outlined,
                        color: Color.fromARGB(255, 221, 2, 78),
                        size: 32,
                      ),
                      title: Text(
                        item['kategori'] ?? "Tidak ada kategori",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(item['catatan'] ?? "-"),

                      // Tambahan onTap ke detail
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => ReportDetailPage(laporan: item),
                          ),
                        ).then((result) {
                          if (result == true) {
                            refreshData(); // refresh setelah edit/delete
                          }
                        });
                      },

                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            // 🔹 Arahkan ke halaman edit
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => ReportEditPage(laporan: item),
                              ),
                            ).then((_) => refreshData());
                          } else if (value == 'delete') {
                            //Panggil API delete
                            bool confirm = await showDialog(
                              context: context,
                              builder:
                                  (context) => AlertDialog(
                                    title: const Text("Konfirmasi"),
                                    content: const Text(
                                      "Apakah Anda yakin ingin menghapus laporan ini?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed:
                                            () => Navigator.pop(context, false),
                                        child: const Text("Batal"),
                                      ),
                                      TextButton(
                                        onPressed:
                                            () => Navigator.pop(context, true),
                                        child: const Text("Hapus"),
                                      ),
                                    ],
                                  ),
                            );

                            if (confirm) {
                              await apiService.deleteLaporan(
                                item['id'].toString(),
                              );
                              refreshData();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Laporan berhasil dihapus"),
                                ),
                              );
                            }
                          }
                        },

                        itemBuilder:
                            (context) => [
                              const PopupMenuItem(
                                value: "edit",
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text("Edit"),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: "delete",
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text("Hapus"),
                                  ],
                                ),
                              ),
                            ],
                      ),
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}

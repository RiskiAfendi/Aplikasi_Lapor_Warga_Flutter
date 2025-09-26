import 'package:flutter/material.dart';
import '../api/api_service.dart';

import 'report/report_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Tambahkan flag untuk memastikan dialog hanya ditampilkan sekali
  static bool _isWelcomeShown = false; // <-- flag

  final ApiService _apiService = ApiService();

  late Future<List<dynamic>> _laporanFuture;

  // BASE URL untuk gambar
  final String baseUrl = "http://192.168.110.53/lapor_warga_api/uploads/";

  @override
  void initState() {
    super.initState();
    _laporanFuture = _apiService.getAllLaporan();

    // Tampilkan dialog hanya jika belum pernah ditampilkan
    if (!_isWelcomeShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text("Selamat datang 👋"),
                content: const Text("Selamat datang di aplikasi Lapor Warga!"),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
        );

        // Auto close setelah 6 detik
        Future.delayed(const Duration(seconds: 6), () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });
      });

      // Tandai sudah ditampilkan
      _isWelcomeShown = true;
    }
  }

  /*
  // fungsi refresh
  Future<void> _refreshLaporan() async {
    setState(() {
      _laporanFuture = _apiService.getAllLaporan();
    });
    await _laporanFuture;
  }
  */
  Future<void> _refreshLaporan() async {
    setState(() {
      _laporanFuture = _apiService.getAllLaporan();
    });
    await _laporanFuture.then((newData) {
      setState(() {
        // Update state with new data
        // Misalnya, Anda dapat mengupdate laporanList dengan newData
        // laporanList = newData;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<dynamic>>(
        future: _laporanFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada laporan.",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final laporanList = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: laporanList.length,
            itemBuilder: (context, index) {
              final laporan = laporanList[index];

              // Untuk debugging: print data laporan ke console
              debugPrint(laporan.toString());

              //  rakit full URL untuk foto
              String? fotoUrl;
              if (laporan['image_url'] != null && laporan['image_url'] != "") {
                fotoUrl = baseUrl + laporan['image_url'];
              }

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => ReportDetailPage(
                              laporan: {
                                ...laporan,
                                "image_url": fotoUrl, // kirim full url
                              },
                            ),
                      ),
                    );
                  },
                  //
                  // Konten kartu laporan
                  child: Row(
                    children: [
                      // Gambar laporan
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                        ),

                        // Gambar laporan
                        child:
                            (laporan['image_url'] != null &&
                                    laporan['image_url'].toString().isNotEmpty)
                                ? Image.network(
                                  laporan['image_url'],
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.broken_image),
                                    );
                                  },
                                )
                                : Container(
                                  width: 100,
                                  height: 100,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported),
                                ),
                      ),

                      // Informasi laporan
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                laporan['kategori'] ?? 'Tanpa Kategori',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                laporan['catatan'] ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    laporan['status'] ?? 'Tidak diketahui',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          (laporan['status'] == "Selesai")
                                              ? Colors.green
                                              : Colors.orange,
                                    ),
                                  ),
                                  Text(
                                    laporan['created_at'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black45,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

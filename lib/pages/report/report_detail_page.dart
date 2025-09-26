import 'package:flutter/material.dart';
import '../../api/api_service.dart'; //  START: Tambahan untuk akses API
import 'report_edit_page.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

class ReportDetailPage extends StatelessWidget {
  final Map<String, dynamic> laporan;

  const ReportDetailPage({super.key, required this.laporan});

  @override
  Widget build(BuildContext context) {
    final ApiService apiService = ApiService();

    //Ambil tanggal dari created_at (bukan 'tanggal')
    String formattedDate = "-";
    if (laporan['created_at'] != null &&
        laporan['created_at'].toString().isNotEmpty) {
      try {
        DateTime dt = DateTime.parse(laporan['created_at']);
        formattedDate = DateFormat("dd MMM yyyy, HH:mm").format(dt);
      } catch (e) {
        formattedDate = laporan['created_at'];
      }
    }

    //parsing latitude & longitude
    double? lat =
        laporan['latitude'] != null && laporan['latitude'] != ""
            ? double.tryParse(laporan['latitude'].toString())
            : null;
    double? lng =
        laporan['longitude'] != null && laporan['longitude'] != ""
            ? double.tryParse(laporan['longitude'].toString())
            : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Detail Laporan",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.purple,
        actions: [
          //  START: Tambahkan menu edit & hapus di appbar
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReportEditPage(laporan: laporan),
                ),
              ).then((_) => Navigator.pop(context, true));
            },
          ),
          //
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () async {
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
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text("Batal"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text("Hapus"),
                        ),
                      ],
                    ),
              );

              if (confirm) {
                await apiService.deleteLaporan(laporan['id'].toString());
                Navigator.pop(context, true); // kembali ke list
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Laporan berhasil dihapus")),
                );
              }
            },
          ),
          //  END
        ],
      ),
      body: SingleChildScrollView(
        //  START: ubah jadi scrollable
        padding: const EdgeInsets.all(16.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.report_problem_outlined,
                      size: 40,
                      color: Colors.deepPurple,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        laporan['kategori'] ?? "Tidak ada kategori",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 30),

                _buildSection("Catatan", laporan['catatan'] ?? "-"),
                const SizedBox(height: 16),

                _buildSection(
                  "Status",
                  laporan['status'] ?? "Belum ada status",
                  valueColor: Colors.blue,
                ),
                const SizedBox(height: 16),

                //pakai formattedDate
                _buildSection("Tanggal", formattedDate),

                const SizedBox(height: 20),

                //
                //  START: Foto Laporan
                if (laporan['image_url'] != null && laporan['image_url'] != "")
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Foto Laporan:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          laporan['image_url'],
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) =>
                                  const Text("Gagal memuat gambar"),
                        ),
                      ),
                    ],
                  ),
                //  END: Foto Laporan
                const SizedBox(height: 20),

                //  START: lokasi
                if (lat != null && lng != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Lokasi Laporan:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(lat, lng),
                              zoom: 15,
                            ),
                            markers: {
                              Marker(
                                markerId: const MarkerId("laporan"),
                                position: LatLng(lat, lng),
                                infoWindow: InfoWindow(
                                  title: laporan['kategori'] ?? "Laporan",
                                  snippet: laporan['catatan'] ?? "",
                                ),
                              ),
                            },
                            zoomControlsEnabled: false,
                          ),
                        ),
                      ),
                    ],
                  ),

                //
                //  END: lokasi
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    String title,
    String value, {
    Color valueColor = Colors.black,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        Text(value, style: TextStyle(fontSize: 16, color: valueColor)),
      ],
    );
  }
}

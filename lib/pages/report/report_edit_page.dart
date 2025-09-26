import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../api/api_service.dart';
import 'package:image_picker/image_picker.dart';

class ReportEditPage extends StatefulWidget {
  final Map<String, dynamic> laporan;

  const ReportEditPage({super.key, required this.laporan});

  @override
  State<ReportEditPage> createState() => _ReportEditPageState();
}

class _ReportEditPageState extends State<ReportEditPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _kategoriController;
  late TextEditingController _catatanController;
  late TextEditingController _latController;
  late TextEditingController _lngController;

  final ApiService apiService = ApiService();

  // Variabel untuk status
  String _status = "Pending";

  // Variabel untuk Maps
  LatLng? _selectedPosition;
  GoogleMapController? _mapController;

  // Variabel untuk pengaturan Maps
  bool _isMapExpanded = false;

  // Variabel untuk gambar
  File? _newImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _kategoriController = TextEditingController(
      text: widget.laporan['kategori'],
    );
    _catatanController = TextEditingController(text: widget.laporan['catatan']);
    _latController = TextEditingController(
      text: widget.laporan['latitude'] ?? "",
    );
    _lngController = TextEditingController(
      text: widget.laporan['longitude'] ?? "",
    );

    //Pastikan status valid
    final validStatus = ["Pending", "Proses", "Selesai"];
    _status =
        validStatus.contains(widget.laporan['status'])
            ? widget.laporan['status']
            : "Pending";

    // Posisi awal dari laporan
    _selectedPosition = LatLng(
      double.tryParse(widget.laporan['latitude'] ?? "0") ?? 0,
      double.tryParse(widget.laporan['longitude'] ?? "0") ?? 0,
    );
  }

  @override
  void dispose() {
    _kategoriController.dispose();
    _catatanController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  // Fungsi pilih gambar
  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _newImage = File(picked.path);
      });
    }
  }

  // Fungsi update laporan
  Future<void> _updateLaporan() async {
    if (_formKey.currentState!.validate()) {
      try {
        final result = await apiService.updateLaporan(
          id: widget.laporan['id'].toString(),
          kategori: _kategoriController.text,
          catatan: _catatanController.text,
          status: _status,
          //lat/long dari map
          latitude: _latController.text,
          longitude: _lngController.text,
          foto: _newImage, // <-- kirim gambar baru bila ada
        );

        if (result['status'] == "success") {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(result['message'])));
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? "Gagal update")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  //update field ketika manual input lat/lng
  void _updatePositionFromText() {
    final lat = double.tryParse(_latController.text);
    final lng = double.tryParse(_lngController.text);
    if (lat != null && lng != null) {
      setState(() {
        _selectedPosition = LatLng(lat, lng);
      });
      _mapController?.animateCamera(CameraUpdate.newLatLng(_selectedPosition!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? fotoUrl =
        widget.laporan['foto']; // <-- ambil dari data laporan

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Laporan",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              //Kategori
              TextFormField(
                controller: _kategoriController,
                decoration: const InputDecoration(
                  labelText: "Kategori",
                  border: OutlineInputBorder(),
                ),
                validator:
                    (value) =>
                        value == null || value.isEmpty ? "Wajib diisi" : null,
              ),

              const SizedBox(height: 16),

              // Catatan
              TextFormField(
                controller: _catatanController,
                decoration: const InputDecoration(
                  labelText: "Catatan",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 16),

              //Status pakai Dropdown
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: "Status",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: "Pending", child: Text("Pending")),
                  DropdownMenuItem(value: "Proses", child: Text("Proses")),
                  DropdownMenuItem(value: "Selesai", child: Text("Selesai")),
                ],
                onChanged: (value) {
                  setState(() {
                    _status = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Gambar Laporan
              Text(
                "Foto Laporan",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Preview gambar lama atau baru
              if (_newImage != null)
                Image.file(_newImage!, height: 200, fit: BoxFit.cover)
              else if (fotoUrl != null && fotoUrl.isNotEmpty)
                Image.network(
                  apiService.getImageUrl(fotoUrl),
                  height: 200,
                  fit: BoxFit.cover,
                )
              else
                Container(
                  height: 200,
                  color: Colors.grey[200],
                  child: const Center(child: Text("Tidak ada foto")),
                ),
              const SizedBox(height: 8),

              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text("Ganti Foto"),
              ),

              const SizedBox(height: 16),
              //

              //Input manual latitude & longitude
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      decoration: const InputDecoration(
                        labelText: "Latitude",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _updatePositionFromText(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      decoration: const InputDecoration(
                        labelText: "Longitude",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _updatePositionFromText(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              //

              // Google Map
              SizedBox(
                height: _isMapExpanded ? 500 : 250, //Expand map
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target:
                        _selectedPosition ??
                        const LatLng(
                          1.466917,
                          102.113322,
                        ), // default Rumah Saya
                    zoom: 15,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  markers:
                      _selectedPosition != null
                          ? {
                            Marker(
                              markerId: const MarkerId("selected"),
                              position: _selectedPosition!,
                              draggable: true,
                              onDragEnd: (newPos) {
                                setState(() {
                                  _selectedPosition = newPos;
                                });
                              },
                            ),
                          }
                          : {},
                  onTap: (latLng) {
                    setState(() {
                      _selectedPosition = latLng;
                    });
                  },
                ),
              ),

              const SizedBox(height: 24),

              //Tombol Simpan
              ElevatedButton.icon(
                onPressed: _updateLaporan,
                icon: const Icon(Icons.save, color: Colors.white),
                label: const Text("Simpan Perubahan"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

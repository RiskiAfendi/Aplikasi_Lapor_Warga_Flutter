import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../api/api_service.dart';

class PetaPage extends StatefulWidget {
  const PetaPage({super.key});

  @override
  State<PetaPage> createState() => _PetaPageState();
}

class _PetaPageState extends State<PetaPage> {
  late GoogleMapController mapController;
  final LatLng _initialPosition = const LatLng(-6.200000, 106.816666);

  Set<Marker> _markers = {};
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  // Ambil data laporan dari API + auto zoom
  Future<void> _loadReports() async {
    try {
      final reports = await ApiService.getReports();
      Set<Marker> loadedMarkers = {};

      for (var report in reports) {
        LatLng pos = LatLng(
          double.parse(report['latitude'].toString()),
          double.parse(report['longitude'].toString()),
        );

        BitmapDescriptor customIcon;
        if (report['foto'] != null && report['foto'].toString().isNotEmpty) {
          final imageUrl = "${ApiService.baseUrl}/uploads/${report['foto']}";
          customIcon = await _getMarkerIconFromUrl(imageUrl, size: 120);
        } else {
          customIcon = BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          );
        }

        loadedMarkers.add(
          Marker(
            markerId: MarkerId(report['id'].toString()),
            position: pos,
            icon: customIcon,
            onTap: () {
              _showReportDetail(report); // popup menampilkan detail
            },
          ),
        );
      }

      setState(() {
        _markers = loadedMarkers;
      });

      // Auto zoom ke semua marker
      if (_markers.isNotEmpty) {
        final bounds = _createBoundsFromMarkers(_markers);
        mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
      }
    } catch (e) {
      debugPrint("Error load reports: $e");
    }
  }

  // Custom marker bulat dengan border putih
  Future<BitmapDescriptor> _getMarkerIconFromUrl(
    String url, {
    int size = 100,
  }) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        return BitmapDescriptor.defaultMarker;
      }

      final bytes = response.bodyBytes;
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: size,
        targetHeight: size,
      );
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final paint = Paint();

      final center = Offset(size / 2, size / 2);
      final radius = size / 2.0;

      // gambar lingkaran (clip)
      final clipPath =
          Path()..addOval(Rect.fromCircle(center: center, radius: radius));
      canvas.clipPath(clipPath);

      // isi foto
      paint.isAntiAlias = true;
      canvas.drawImage(image, Offset(0, 0), paint);

      // border putih
      final borderPaint =
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4;
      canvas.drawCircle(center, radius, borderPaint);

      final uiImage = await recorder.endRecording().toImage(size, size);
      final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
      return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
    } catch (e) {
      debugPrint("Marker icon error: $e");
      return BitmapDescriptor.defaultMarker;
    }
  }

  //Hitung bounding box semua marker
  LatLngBounds _createBoundsFromMarkers(Set<Marker> markers) {
    double? x0, x1, y0, y1;
    for (var marker in markers) {
      if (x0 == null) {
        x0 = x1 = marker.position.latitude;
        y0 = y1 = marker.position.longitude;
      } else {
        if (marker.position.latitude > x1!) x1 = marker.position.latitude;
        if (marker.position.latitude < x0) x0 = marker.position.latitude;
        if (marker.position.longitude > y1!) y1 = marker.position.longitude;
        if (marker.position.longitude < y0!) y0 = marker.position.longitude;
      }
    }
    return LatLngBounds(
      southwest: LatLng(x0!, y0!),
      northeast: LatLng(x1!, y1!),
    );
  }

  //Fokus ke lokasi user
  Future<void> _goToMyLocation() async {
    final location = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() {
      _currentPosition = location;
    });
    mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(location.latitude, location.longitude),
          zoom: 16,
        ),
      ),
    );
  }

  // Popup detail laporan (gambar + deskripsi fix)
  void _showReportDetail(dynamic report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (report['foto'] != null &&
                    report['foto'].toString().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      "${ApiService.baseUrl}/uploads/${report['foto']}",
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  report['judul'] ?? "Laporan",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  report['deskripsi'] ?? "Tidak ada deskripsi",
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: CameraPosition(
          target: _initialPosition,
          zoom: 12.0,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        markers: _markers,
      ),

      //tombol custom untuk fokus ke lokasi user
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 60),
        child: FloatingActionButton.small(
          backgroundColor: Colors.white,
          child: const Icon(Icons.my_location, color: Colors.purple),
          onPressed: _goToMyLocation,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  //final String baseUrl = "http://192.168.110.53/lapor_warga_api";

  static const String baseUrl = "http://192.168.110.53/lapor_warga_api";
  // helper untuk gambar
  String getImageUrl(String fileName) {
    return "$baseUrl/uploads/$fileName";
  }

  //Ambil semua laporan dari API
  static Future<List<dynamic>> getReports() async {
    final response = await http.get(Uri.parse("$baseUrl/read_laporan.php"));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Gagal ambil laporan dari server");
    }
  }

  // --- LOGIN ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login.php'),
      body: {'email': email, 'password': password},
    );

    // Tambahan debug: cetak response asli
    print("LOGIN response raw: ${response.body}");

    if (response.statusCode == 200) {
      try {
        return json.decode(response.body);
      } catch (e) {
        throw Exception("Response bukan JSON valid: ${response.body}");
      }
    } else {
      throw Exception("Gagal login. Status: ${response.statusCode}");
    }
  }

  // --- REGISTER ---
  Future<Map<String, dynamic>> register(
    String nama,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register.php'),
      body: {'nama': nama, 'email': email, 'password': password},
    );

    // Tambahan debug: cetak response asli
    print("REGISTER response raw: ${response.body}");

    if (response.statusCode == 200) {
      try {
        return json.decode(response.body);
      } catch (e) {
        throw Exception("Response bukan JSON valid: ${response.body}");
      }
    } else {
      throw Exception("Gagal register. Status: ${response.statusCode}");
    }
  }

  // --- READ LAPORAN ---
  Future<List<dynamic>> getAllLaporan() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/read_laporan.php"));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Gagal memuat laporan. Status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Terjadi error: $e");
    }
  }

  // --- CREATE LAPORAN ---
  Future<Map<String, dynamic>> createLaporan({
    required String userId,
    required String kategori,
    required String catatan,
    required File gambar,
    required String latitude,
    required String longitude,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/create_laporan.php'),
      );

      request.fields['user_id'] = userId;
      request.fields['kategori'] = kategori;
      request.fields['catatan'] = catatan;
      request.fields['latitude'] = latitude;
      request.fields['longitude'] = longitude;
      request.fields['user_id'] = userId;

      request.files.add(await http.MultipartFile.fromPath('foto', gambar.path));

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      // Tambahan debug
      print("CREATE LAPORAN raw: $responseBody");

      if (response.statusCode == 200) {
        return json.decode(responseBody);
      } else {
        throw Exception(
          'Gagal mengirim laporan. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Terjadi error: $e');
    }
  }

  // --- UPDATE LAPORAN ---
  Future<Map<String, dynamic>> updateLaporan({
    required String id,
    required String kategori,
    required String catatan,
    required String status,
    String? latitude,
    String? longitude,
    File? foto,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/update_laporan.php');
      var request = http.MultipartRequest('POST', uri);

      request.fields['id'] = id.toString();
      request.fields['kategori'] = kategori;
      request.fields['catatan'] = catatan;
      request.fields['status'] = status;
      request.fields['latitude'] = latitude ?? "";
      request.fields['longitude'] = longitude ?? "";

      //jika ada foto baru, sertakan di request
      if (foto != null) {
        request.files.add(await http.MultipartFile.fromPath('foto', foto.path));
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      print("UPDATE LAPORAN raw: $responseBody");

      if (response.statusCode == 200) {
        return json.decode(responseBody);
      } else {
        throw Exception(
          'Gagal memperbarui laporan. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Terjadi error: $e');
    }
  }

  // --- DELETE LAPORAN ---
  Future<Map<String, dynamic>> deleteLaporan(String id) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/delete_laporan.php"),
        body: {'id': id},
      );

      // Tambahan debug
      print("DELETE LAPORAN raw: ${response.body}");

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
          'Gagal menghapus laporan. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Terjadi error: $e');
    }
  }

  // --- GET LAPORAN USER (opsional untuk ProfilePage) ---
  Future<List<dynamic>> getUserLaporan(String userId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/read_laporan.php?user_id=$userId"),
    );

    //Tambahan debug
    print("UPDATE LAPORAN raw: ${response.body}");

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Gagal memuat laporan user");
    }
  }
}

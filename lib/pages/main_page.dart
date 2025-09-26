import 'package:flutter/material.dart';
import 'home_page.dart';
import 'peta_page.dart';
//import 'report_list_page.dart';
import 'profile_page.dart';
import 'add_laporan_page.dart';

import 'report/report_list_page.dart';
import 'report/report_detail_page.dart';
import 'report/report_edit_page.dart';

// tambahkan import untuk SharedPreferences & jsonDecode
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // Indeks untuk melacak tab/menu mana yang sedang aktif
  int _selectedIndex = 0;

  static final List<Widget> _pages = <Widget>[
    const HomePage(),
    const PetaPage(),
    const ReportListPage(),
    const ProfilePage(),
  ];

  // Daftar judul untuk AppBar yang akan berubah sesuai halaman
  static const List<String> _pageTitles = <String>[
    'Laporan Warga',
    'Peta Persebaran',
    'Laporan Saya',
    'Profil Saya',
  ];

  // Fungsi yang akan dipanggil saat item di menu bawah di-tap/klik
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // ambil userId dari SharedPreferences sebelum pindah ke AddLaporanPage
  Future<void> _navigateToAddReportPage() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr == null) return;

    final user = jsonDecode(userStr);
    final userId = user['id'].toString();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddLaporanPage(userId: userId)),
    ).then((_) {
      // nanti bisa tambahkan refresh list laporan
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: Text(
          _pageTitles.elementAt(_selectedIndex),
          style: const TextStyle(
            fontWeight: FontWeight.bold, // 🔴 teks putih tebal
          ),
        ),
        elevation: 1,
      ),

      //
      body: _pages.elementAt(_selectedIndex),
      //
      //
      //FAB hanya di MainPage, warna tetap ungu, ikon putih tebal
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddReportPage,
        backgroundColor: Colors.purple,
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 36,
          weight: 800,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      //
      //Custom BottomAppBar (dengan notch buat FAB)
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        clipBehavior: Clip.antiAlias,
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            //
            IconButton(
              icon: Icon(
                _selectedIndex == 0 ? Icons.home : Icons.home_outlined,
                color: _selectedIndex == 0 ? Colors.purple : Colors.grey,
              ),
              onPressed: () => _onItemTapped(0),
            ),
            //
            IconButton(
              icon: Icon(
                _selectedIndex == 1 ? Icons.map : Icons.map_outlined,
                color: _selectedIndex == 1 ? Colors.purple : Colors.grey,
              ),
              onPressed: () => _onItemTapped(1),
            ),
            //
            const SizedBox(width: 40),
            //
            IconButton(
              icon: Icon(
                _selectedIndex == 2 ? Icons.list_alt : Icons.list_alt_outlined,
                color: _selectedIndex == 2 ? Colors.purple : Colors.grey,
              ),
              onPressed: () => _onItemTapped(2),
            ),
            IconButton(
              icon: Icon(
                _selectedIndex == 3 ? Icons.person : Icons.person_outline,
                color: _selectedIndex == 3 ? Colors.purple : Colors.grey,
              ),
              onPressed: () => _onItemTapped(3),
            ),
          ],
        ),
      ),
    );
  }
}

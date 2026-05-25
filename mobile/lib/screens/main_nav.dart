import 'package:flutter/material.dart';
import 'home.dart'; 
import 'donation_form_page.dart'; 

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _currentIndex = 0;

  // Daftar Halaman untuk Tab Navigasi
  final List<Widget> _pages = [
    const HomePage(),
    const Center(child: Text('Halaman Profil (Placeholder)')),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: _pages[_currentIndex],

      floatingActionButton: Container(
        height: 68,
        width: 68,
        margin: const EdgeInsets.only(top: 10), // Memberikan efek melayang naik sedikit
        child: FloatingActionButton(
          onPressed: () async {
            final result = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => const DonationFormPage(autoScan: true),
              ),
            );
            if (result == true) {
              debugPrint('Setoran sampah berhasil dilakukan!');
            }
          },
          backgroundColor: colorScheme.primary, 
          elevation: 6,
          shape: const CircleBorder(), 
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.qr_code_scanner_rounded,
                color: Colors.white,
                size: 28,
              ),
              SizedBox(height: 2),
              Text(
                'Scan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              )
            ],
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        padding: EdgeInsets.zero,
        height: 65,
        color: colorScheme.surface, // Menggunakan warna putih/surface bawaan tema light Anda
        shape: const CircularNotchedRectangle(), // Membuat efek coakan melingkar mengikuti bentuk FAB
        notchMargin: 8.0, // Jarak renggang antara pinggiran coakan dengan tombol bulat
        elevation: 10,
        shadowColor: Colors.black.withOpacity(0.4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Tombol Menu Kiri: Home
            _buildNavItem(
              index: 0,
              icon: Icons.home_rounded,
              label: 'Home',
              activeColor: colorScheme.primary,
            ),
            
            // Jarak Spasi Kosong Tengah agar icon tidak tertabrak oleh struktur FAB bulat
            const SizedBox(width: 48),
            
            // Tombol Menu Kanan: Profil
            _buildNavItem(
              index: 1,
              icon: Icons.person_rounded,
              label: 'Profil',
              activeColor: colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  // Widget Pembantu untuk Membuat Item Navigasi yang Konsisten
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required Color activeColor,
  }) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _currentIndex = index;
            });
          },
          splashColor: activeColor.withOpacity(0.1),
          highlightColor: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? activeColor : Colors.grey[400],
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? activeColor : Colors.grey[500],
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
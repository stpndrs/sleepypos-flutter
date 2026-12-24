import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sleepypos/app/theme.dart';

class Wrapper extends StatefulWidget {
  final Widget content;
  final String pageTitle;

  const Wrapper({super.key, required this.content, required this.pageTitle});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class MenuItem {
  final String label;
  final String path;
  final String iconPath;

  const MenuItem({
    required this.label,
    required this.path,
    required this.iconPath,
  });
}

class _WrapperState extends State<Wrapper> {
  bool isSidebarOpen = false;

  final List<MenuItem> menuItems = [
    const MenuItem(
      label: 'Dashboard',
      path: '/dashboard',
      iconPath: 'assets/icons/dashboard.svg',
    ),
    const MenuItem(
      label: 'Pengguna',
      path: '/users',
      iconPath: 'assets/icons/users.svg',
    ),
    const MenuItem(
      label: 'Pelanggan',
      path: '/customers',
      iconPath: 'assets/icons/customers.svg',
    ),
    const MenuItem(
      label: 'Produk',
      path: '/products',
      iconPath: 'assets/icons/products.svg',
    ),
    const MenuItem(
      label: 'Stok Produk',
      path: '/stocks',
      iconPath: 'assets/icons/stocks.svg',
    ),
    const MenuItem(
      label: 'Penjualan',
      path: '/sales',
      iconPath: 'assets/icons/sales.svg',
    ),
    const MenuItem(
      label: 'Pembelian',
      path: '/purchases',
      iconPath: 'assets/icons/purchases.svg',
    ),
    const MenuItem(
      label: 'Laporan',
      path: '/report',
      iconPath: 'assets/icons/report.svg',
    ),
    const MenuItem(
      label: 'Penyimpanan',
      path: '/inventories',
      iconPath: 'assets/icons/inventories.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final sidebarWidth = screenWidth * 0.78; // Lebar sidebar sekitar 78% layar
    final currentPath = ModalRoute.of(context)?.settings.name;
    final activeIndex = menuItems.indexWhere((m) => m.path == currentPath);

    return Scaffold(
      body: Stack(
        children: [
          // 1. LAPISAN UTAMA: Halaman Konten + AppBar
          Column(
            children: [
              AppBar(
                scrolledUnderElevation: 0,
                leadingWidth: 64,
                leading: InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () => setState(() => isSidebarOpen = true),
                  child: Center(
                    child: SvgPicture.asset(
                      "assets/icons/menu.svg",
                      width: 16,
                      height: 16,
                    ),
                  ),
                ),
                title: Text(
                  widget.pageTitle,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 20,
                    color: AppTheme.blackColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(child: widget.content),
            ],
          ),

          // 2. OVERLAY GELAP: Muncul saat sidebar terbuka & menutup saat diklik
          if (isSidebarOpen)
            GestureDetector(
              onTap: () => setState(() => isSidebarOpen = false),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isSidebarOpen ? 1.0 : 0.0,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.65),
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),

          // 3. PANEL SIDEBAR PUTIH: Bergeser masuk dari kiri penuh dari atas ke bawah
          AnimatedPositioned(
            duration: const Duration(milliseconds: 350),
            curve: Curves.fastOutSlowIn,
            top: 0,
            bottom: 0,
            left: isSidebarOpen ? 0 : -sidebarWidth,
            width: sidebarWidth,
            child: Material(
              color: Colors.white,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER SIDEBAR: Logo SleepyPOS & Tombol X
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.blackColor,
                                  ),
                                  children: [
                                    TextSpan(text: 'Sleepy'),
                                    TextSpan(
                                      text: 'POS',
                                      style: TextStyle(
                                        color: Color(0xFFFF6B00),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'POINT OF SALE',
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 10,
                                  letterSpacing: 1.2,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: () =>
                                setState(() => isSidebarOpen = false),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // LABEL KATEGORI
                      const Padding(
                        padding: EdgeInsets.only(left: 12, bottom: 8),
                        child: Text(
                          'MENU UTAMA',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      // DAFTAR MENU (Scrollable jika layar pendek)
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: menuItems.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 4),
                          itemBuilder: (context, index) {
                            final item = menuItems[index];
                            final isSelected = activeIndex == index;

                            return InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                setState(() => isSidebarOpen = false);
                                if (item.path == currentPath) return;
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  item.path,
                                  (route) => false,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFFFF0E6)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isSelected
                                      ? Border.all(
                                          color: const Color(0xFFFFD4BA),
                                          width: 1,
                                        )
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      item.iconPath, // contoh: 'assets/images/dashboard.svg'
                                      width: 20,
                                      height: 20,
                                      // Mewarnai ulang ikon SVG sesuai status aktif/nonaktif
                                      colorFilter: ColorFilter.mode(
                                        isSelected
                                            ? const Color(0xFFA43D00)
                                            : Colors.grey.shade600,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Text(
                                      item.label,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? const Color(0xFFA43D00)
                                            : Colors.grey.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const Divider(
                        height: 24,
                        thickness: 1,
                        color: Color(0xFFEEEEEE),
                      ),

                      // PROFIL PENGGUNA
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Masuk sebagai',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Stevan Andreas',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E1E1E),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Owner',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // TOMBOL KELUAR
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // Logika logout
                          },
                          icon: Icon(
                            Icons.logout,
                            size: 18,
                            color: Colors.grey.shade700,
                          ),
                          label: Text(
                            'Keluar',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              color: Colors.grey.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

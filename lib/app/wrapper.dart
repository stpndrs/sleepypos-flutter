import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sleepypos/app/theme.dart';

class Wrapper extends StatelessWidget {
  final Widget content;
  final String pageTitle;
  final int? activeIndex;

  const Wrapper({
    super.key,
    required this.content,
    required this.pageTitle,
    this.activeIndex,
  });

  static const List<MenuItem> menuItems = [
    MenuItem(
      label: 'Dashboard',
      path: '/dashboard',
      iconPath: 'assets/icons/dashboard.svg',
    ),
    MenuItem(
      label: 'Produk',
      path: '/products',
      iconPath: 'assets/icons/products.svg',
    ),
    MenuItem(
      label: 'Penjualan',
      path: '/sales',
      iconPath: 'assets/icons/sales.svg',
    ),
    MenuItem(
      label: 'Pembelian',
      path: '/purchases',
      iconPath: 'assets/icons/purchases.svg',
    ),
    // MenuItem(
    //   label: 'Profile',
    //   path: '/profile',
    //   iconPath: 'assets/icons/profile.svg',
    // ),
  ];

  // Deteksi otomatis indeks menu aktif berdasarkan route halaman saat ini
  int _getCurrentIndex(BuildContext context) {
    if (activeIndex != null) return activeIndex!;

    final currentRoute = ModalRoute.of(context)?.settings.name;
    if (currentRoute != null) {
      final index = menuItems.indexWhere((item) => item.path == currentRoute);
      if (index != -1) return index;
    }

    return 0; // Fallback ke Dashboard jika route tidak cocok
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          pageTitle,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 20,
            color: AppTheme.blackColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: content,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFFFEFE6), width: 1)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(menuItems.length, (index) {
                final item = menuItems[index];
                final isSelected = currentIndex == index;

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      // Mencegah reload halaman jika menu yang sama diklik
                      if (isSelected) return;

                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        item.path,
                        (route) => false,
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFFFEFE6)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: SvgPicture.asset(
                            item.iconPath,
                            width: 22,
                            height: 22,
                            colorFilter: ColorFilter.mode(
                              isSelected
                                  ? const Color(0xFFA43D00)
                                  : Colors.grey.shade600,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFFA43D00)
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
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

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/app/wrapper.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sleepypos/models/user_model.dart';
import 'package:sleepypos/app/single_wrapper.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/screens/auth/login_screen.dart';
import 'package:sleepypos/screens/sale/form_sale_screen.dart';
import 'package:sleepypos/screens/sale/view_sale_screen.dart';
import 'package:sleepypos/screens/user/form_user_screen.dart';
import 'package:sleepypos/screens/user/view_user_screen.dart';
import 'package:sleepypos/screens/sale/detail_sale_screen.dart';
import 'package:sleepypos/screens/sale/report_sale_screen.dart';
import 'package:sleepypos/screens/sale/overview_sale_screen.dart';
import 'package:sleepypos/screens/dashboard/dashboard_screen.dart';
import 'package:sleepypos/screens/product/form_product_screen.dart';
import 'package:sleepypos/screens/product/view_product_screen.dart';
import 'package:sleepypos/screens/purchase/form_purchase_screen.dart';
import 'package:sleepypos/screens/purchase/view_purchase_screen.dart';
import 'package:sleepypos/screens/purchase/detail_purchase_screen.dart';
import 'package:sleepypos/screens/purchase/report_purchase_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (context) =>
            const LoginScreen(), // Add const to screen widgets
        '/dashboard': (context) =>
            const Wrapper(content: DashboardScreen(), pageTitle: "Dashboard"),
        '/users': (context) => const Wrapper(
          content: ViewUserScreen(),
          pageTitle: "Daftar Pengguna",
        ),
        '/users/create': (context) => const SingleWrapper(
          content: FormUserScreen(),
          pageTitle: "Tambah Pengguna",
        ),
        '/users/edit': (context) {
          final user = ModalRoute.of(context)?.settings.arguments as UserModel?;

          return SingleWrapper(
            content: FormUserScreen(user: user),
            pageTitle: "Edit Pengguna",
          );
        },
        '/purchases': (context) => const Wrapper(
          content: ViewPurchaseScreen(),
          pageTitle: "Daftar Pembelian",
        ),
        '/purchases/create': (context) => const FormPurchaseScreen(),
        '/purchases/edit': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          PurchaseModel? purchase;
          if (args is PurchaseModel) {
            purchase = args;
          } else if (args is String) {
            purchase = PurchaseModel(
              id: args,
              code: '',
              buyerName: '',
              date: DateTime.now(),
              notes: '',
              items: const [],
            );
          }
          return FormPurchaseScreen(purchase: purchase);
        },
        '/purchases/detail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          PurchaseModel? purchase;
          if (args is PurchaseModel) {
            purchase = args;
          } else if (args is String) {
            purchase = PurchaseModel(
              id: args,
              code: '',
              buyerName: '',
              date: DateTime.now(),
              notes: '',
              items: const [],
            );
          }
          return purchase == null
              ? const Scaffold(
                  body: EmptyDataCard(message: 'Data pembelian tidak tersedia'),
                )
              : DetailPurchaseScreen(purchase: purchase);
        },
        '/report': (context) => const Wrapper(
          content: ReportPurchaseScreen(),
          pageTitle: "Laporan Pembelian",
        ),
        '/products': (context) => const Wrapper(
          content: ViewProductScreen(),
          pageTitle: "Daftar Produk",
        ),
        '/products/create': (context) => const SingleWrapper(
          content: FormProductScreen(),
          pageTitle: "Tambah Produk",
        ),
        '/products/edit': (context) {
          final id = ModalRoute.of(context)?.settings.arguments as String?;

          return SingleWrapper(
            content: FormProductScreen(id: id),
            pageTitle: "Edit Produk",
          );
        },
        '/sales': (context) => const Wrapper(
          content: ViewSaleScreen(),
          pageTitle: "Daftar Penjualan",
        ),
        '/sales/detail': (context) {
          final id = ModalRoute.of(context)?.settings.arguments as String?;

          return SingleWrapper(
            content: DetailSaleScreen(id: id),
            pageTitle: "Detail Transaksi",
          );
        },
        '/sales/edit': (context) {
          final id = ModalRoute.of(context)?.settings.arguments as String?;

          return FormSaleScreen(id: id);
        },
        '/sales/create': (context) => const FormSaleScreen(),
        '/sales/overview': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as SaleOverviewArgs?;

          return SingleWrapper(
            content: OverviewSaleScreen(args: args),
            pageTitle: "Ringkasan & Pembayaran",
            );
         },
         '/sales/report': (context) => const SingleWrapper(
          content: ReportSaleScreen(),
          pageTitle: "Laporan Penjualan",
        ),      
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ImageDialog extends StatelessWidget {
  final String imageUrl;
  final String caption;
  const ImageDialog({super.key, required this.imageUrl, required this.caption});

  @override
  Widget build(BuildContext context) {
    final baseUrl = dotenv.get('API_URL');
    return AlertDialog(
      backgroundColor: Color(0xFFFFFFFFF),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            style: IconButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              padding: EdgeInsets.all(6.0),
              foregroundColor: Color(0xFFFFFFFF),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Image.network(
            baseUrl + imageUrl,
            width: 350.0,
            errorBuilder: (context, error, stackTrace) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                CustomSnackbar.danger(
                  context,
                  "Gagal memuat foto, terjadi kesalahan pada sistem",
                );
              });
              return const Icon(
                Icons.broken_image,
                size: 80,
                color: Colors.grey,
              );
            },
          ),
          Text(
            caption,
            style: TextStyle(
              fontFamily: 'Onest',
              color: AppTheme.blackColor,
              fontSize: 20.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

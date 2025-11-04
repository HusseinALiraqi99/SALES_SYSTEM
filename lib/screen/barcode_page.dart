import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sales_system/database/app_db.dart';
import 'package:sales_system/screen/add_product_page.dart';
import 'package:sales_system/screen/product_list_page.dart';

class BarcodePage extends StatefulWidget {
  const BarcodePage({super.key});

  @override
  State<BarcodePage> createState() => _BarcodePageState();
}

class _BarcodePageState extends State<BarcodePage> {
  bool _isProcessing = false;
  final MobileScannerController controller = MobileScannerController();

  Future<void> handleBarcode(String barcode) async {
    final existingProduct =
        await AppDatabase.instance.getProductByBarcode(barcode);

    if (existingProduct != null) {
      // ✅ المنتج موجود → الذهاب إلى صفحة قائمة المنتجات
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProductListPage()),
      );
    } else {
      // ❌ المنتج غير موجود → الذهاب إلى صفحة الإضافة
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AddProductPage(barcode: barcode)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مسح الباركود'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.flip_camera_android),
            onPressed: () => controller.switchCamera(),
          ),
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          /// الكاميرا
          MobileScanner(
            controller: controller,
            onDetect: (capture) async {
              if (_isProcessing) return;
              _isProcessing = true;

              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                final String code = barcodes.first.rawValue!;
                await handleBarcode(code);
              }

              _isProcessing = false;
            },
          ),

          /// المربع الإرشادي في المنتصف
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.greenAccent,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(12),
                color: Colors.black.withOpacity(0.1),
              ),
            ),
          ),

          /// النص في الأسفل
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.all(12),
              child: const Text(
                'وجّه الباركود داخل المربع للمسح',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sales_system/screen/List%20of%20saved%20products.dart';
import '../database/app_db.dart';
import '../model/product.dart';

class AddProductPage extends StatefulWidget {
  final String barcode;
  const AddProductPage({super.key, required this.barcode});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  void saveProduct() async {
    if (nameController.text.isEmpty || priceController.text.isEmpty) return;

    final product = Product(
      barcode: widget.barcode,
      name: nameController.text,
      price: double.parse(priceController.text),
    );

    await AppDatabase.instance.insertProduct(product);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ المنتج بنجاح ✅')),
    );

    Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (_) => const Listofsavedproducts()),
);

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة منتج')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('الباركود: ${widget.barcode}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'اسم المنتج'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'السعر'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveProduct,
              child: const Text('حفظ المنتج'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../database/app_db.dart';
import '../model/product.dart';
import 'barcode_page.dart';
import '../widgets/product_card.dart';
import 'product_list_page.dart'; // ✅ تأكد أنك أضفت هذا الاستيراد

class Listofsavedproducts extends StatefulWidget {
  const Listofsavedproducts({super.key});

  @override
  State<Listofsavedproducts> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<Listofsavedproducts> {
  List<Product> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final data = await AppDatabase.instance.getAllProducts();
    setState(() => products = data);
  }

  @override
  Widget build(BuildContext context) {
    // حساب المجموع الكلي للأسعار
    double totalPrice =
        products.fold(0.0, (sum, product) => sum + product.price);

    return Scaffold(
      appBar: AppBar(
        title: const Text('قائمة المنتجات المحفوظة'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // ✅ الرجوع إلى صفحة ProductListPage
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProductListPage()),
            );
          },
        ),
      ),
      body: products.isEmpty
          ? const Center(child: Text('لا توجد منتجات بعد'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return ProductCard(product: products[index]);
                    },
                  ),
                ),
                // ✅ قسم عرض المجموع الكلي
                Container(
                  color: Colors.blue.shade50,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'إجمالي المبلغ:',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${totalPrice.toStringAsFixed(2)} د.ع',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BarcodePage()),
          );
          loadProducts();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

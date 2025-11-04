import 'package:flutter/material.dart';
import 'package:sales_system/screen/List%20of%20saved%20products.dart';
import '../database/app_db.dart';
import '../model/product.dart';
import 'barcode_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<Product> products = [];
  Map<int, int> quantities = {}; // 👈 لتخزين عدد كل منتج

  double get totalPrice => products.fold(
        0,
        (sum, product) => sum + (product.price * (quantities[product.id] ?? 1)),
      );

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final data = await AppDatabase.instance.getAllProducts();
    setState(() {
      products = data;
      for (var p in products) {
        quantities[p.id!] = 1; // 👈 القيمة الابتدائية لكل منتج
      }
    });
  }

  void increaseQuantity(int id) {
    setState(() {
      quantities[id] = (quantities[id] ?? 1) + 1;
    });
  }

  void decreaseQuantity(int id) {
    setState(() {
      if ((quantities[id] ?? 1) > 1) {
        quantities[id] = (quantities[id]! - 1);
      }
    });
  }

  Future<void> deleteProduct(int id) async {
    await AppDatabase.instance.deleteProduct(id);
    await loadProducts();
  }

  Future<void> editProduct(Product product) async {
    final nameController = TextEditingController(text: product.name);
    final priceController = TextEditingController(text: product.price.toString());

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تعديل المنتج'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'الاسم')),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'السعر'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updated = product.copyWith(
                name: nameController.text,
                price: double.tryParse(priceController.text) ?? product.price,
              );
              await AppDatabase.instance.updateProduct(updated);
              Navigator.pop(context);
              loadProducts();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قائمة المنتجات'), centerTitle: true),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'نظام المبيعات',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('المنتجات المحفوظة'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Listofsavedproducts()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('مسح باركود'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BarcodePage()),
                );
                loadProducts();
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('لا توجد منتجات بعد'))
                : ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final quantity = quantities[product.id] ?? 1;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: ListTile(
                          title: Text(product.name),
                          subtitle: Text(
                            'السعر للوحدة: ${product.price.toStringAsFixed(2)} د.ع\n'
                            'الإجمالي: ${(product.price * quantity).toStringAsFixed(2)} د.ع',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle, color: Colors.red),
                                onPressed: () => decreaseQuantity(product.id!),
                              ),
                              Text(
                                '$quantity',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle, color: Colors.green),
                                onPressed: () => increaseQuantity(product.id!),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => editProduct(product),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteProduct(product.id!),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            color: Colors.blue.shade50,
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'إجمالي المبلغ:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${totalPrice.toStringAsFixed(2)} د.ع',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

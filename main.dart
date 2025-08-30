import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Product App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ProductScreen(),
    );
  }
}

// Product model
class Product {
  String? id;
  String? productCode;
  String? productName;
  String? qty;
  String? unitPrice;
  String? totalPrice;
  String? imgUrl;

  Product({
    this.id,
    this.productCode,
    this.productName,
    this.qty,
    this.unitPrice,
    this.totalPrice,
    this.imgUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? '',
      productCode: json['ProductCode']?.toString() ?? '',
      productName: json['ProductName'] ?? '',
      qty: json['Qty']?.toString() ?? '0',
      unitPrice: json['UnitPrice']?.toString() ?? '0',
      totalPrice: json['TotalPrice']?.toString() ?? '0',
      imgUrl: json['Img'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "ProductCode": productCode,
      "ProductName": productName,
      "Qty": qty,
      "UnitPrice": unitPrice,
      "TotalPrice": totalPrice,
      "Img": imgUrl,
    };
  }
}

// Product screen
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<Product> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  // Fetch products
  Future<void> fetchProducts() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse('http://35.73.30.144:2008/api/v1/ReadProduct');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List data = decoded['data'] ?? [];

        setState(() {
          products = data
              .map<Product>((item) => Product.fromJson(item))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        debugPrint("Fetch failed: ${response.statusCode}");
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Fetch error: $e");
    }
  }

  // Add product
  Future<void> addProduct(Product product) async {
    product.totalPrice =
        (double.tryParse(product.qty ?? '0')! *
                double.tryParse(product.unitPrice ?? '0')!)
            .toString();

    try {
      final url = Uri.parse('http://35.73.30.144:2008/api/v1/CreateProduct');
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(product.toJson()),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product added successfully")),
        );
        setState(() {
          products.add(product);
        });
        fetchProducts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Add failed: ${response.statusCode}")),
        );
      }
    } catch (e) {
      debugPrint("Add error: $e");
    }
  }

  // Update product
  Future<void> updateProduct(Product product) async {
    product.totalPrice =
        (double.tryParse(product.qty ?? '0')! *
                double.tryParse(product.unitPrice ?? '0')!)
            .toString();

    try {
      final url = Uri.parse(
        'http://35.73.30.144:2008/api/v1/UpdateProduct/${product.id}',
      );
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(product.toJson()),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product updated successfully")),
        );
        fetchProducts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Update failed: ${response.statusCode}")),
        );
      }
    } catch (e) {
      debugPrint("Update error: $e");
    }
  }

  // Using Delete Api
  Future<void> deleteProduct(String? id) async {
    if (id == null || id.isEmpty) return;

    try {
      final url = Uri.parse(
        'http://35.73.30.144:2008/api/v1/DeleteProduct/$id',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product deleted successfully")),
        );
        fetchProducts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Delete failed: ${response.statusCode}")),
        );
      }
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  void showAddDialog() {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final qtyController = TextEditingController();
    final priceController = TextEditingController();
    final imgController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Product"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: "Product Code"),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: qtyController,
                decoration: const InputDecoration(labelText: "Quantity"),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: "Unit Price"),
              ),
              TextField(
                controller: imgController,
                decoration: const InputDecoration(labelText: "Image URL"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final product = Product(
                productCode: codeController.text,
                productName: nameController.text,
                qty: qtyController.text,
                unitPrice: priceController.text,
                imgUrl: imgController.text,
              );
              Navigator.pop(context);
              addProduct(product);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void showEditDialog(Product product) {
    final codeController = TextEditingController(text: product.productCode);
    final nameController = TextEditingController(text: product.productName);
    final qtyController = TextEditingController(text: product.qty);
    final priceController = TextEditingController(text: product.unitPrice);
    final imgController = TextEditingController(text: product.imgUrl);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Product"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: "Product Code"),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: qtyController,
                decoration: const InputDecoration(labelText: "Quantity"),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: "Unit Price"),
              ),
              TextField(
                controller: imgController,
                decoration: const InputDecoration(labelText: "Image URL"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              product.productCode = codeController.text;
              product.productName = nameController.text;
              product.qty = qtyController.text;
              product.unitPrice = priceController.text;
              product.imgUrl = imgController.text;
              Navigator.pop(context);
              updateProduct(product);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Products"), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchProducts,
              child: products.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 300),
                        Center(child: Text("No products available")),
                      ],
                    )
                  : ListView.separated(
                      itemCount: products.length,
                      separatorBuilder: (_, __) =>
                          const Divider(indent: 110, endIndent: 40),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 40,
                            backgroundImage:
                                product.imgUrl != null &&
                                    product.imgUrl!.isNotEmpty
                                ? NetworkImage(product.imgUrl!)
                                : null,
                            child:
                                product.imgUrl == null ||
                                    product.imgUrl!.isEmpty
                                ? const Icon(Icons.inventory)
                                : null,
                          ),
                          title: Text(product.productName ?? "No name"),
                          subtitle: Text(
                            "Code: ${product.productCode}  |  Qty: ${product.qty}  |  Price: ${product.unitPrice}  |  Total Price: ${product.totalPrice}",
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == "edit") {
                                showEditDialog(product);
                              } else if (value == "delete") {
                                deleteProduct(product.id);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: "edit",
                                child: Row(
                                  children: [
                                    Icon(Icons.edit),
                                    SizedBox(width: 8),
                                    Text("Edit"),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: "delete",
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text("Delete"),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: isLoading
          ? null
          : FloatingActionButton(
              onPressed: showAddDialog,
              child: const Icon(Icons.add),
            ),
    );
  }
}

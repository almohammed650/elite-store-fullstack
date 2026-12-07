import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String baseApiUrl = 'http://localhost:8081/elite_api/api.php';

// 1. صفحة سلة المشتريات بالهوية الفاخرة
class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  const CartScreen({super.key, required this.cartItems});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _nameController = TextEditingController();
  bool _isSubmitting = false;

  double get _totalPrice {
    return widget.cartItems.fold(0.0, (sum, item) {
      final raw = item['price'].toString().replaceAll('ر.س', '').replaceAll(',', '').trim();
      return sum + (double.tryParse(raw) ?? 0.0);
    });
  }

  Future<void> _submitOrderToPhpApi() async {
    final customerName = _nameController.text.trim().isEmpty ? 'عميل المتجر' : _nameController.text.trim();
    final productIds = widget.cartItems.map((e) => e['id']).toList();

    setState(() => _isSubmitting = true);
    try {
      final response = await http.post(
        Uri.parse('$baseApiUrl?action=create_order'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'customer_name': customerName, 'product_ids': productIds}),
      );

      if (response.statusCode == 200 && mounted) {
        setState(() => widget.cartItems.clear());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إرسال وحفظ طلبك بنجاح! 🎉'),
            backgroundColor: Color(0xFF14B8A6),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: const Text('سلة المشتريات', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
        ),
        body: widget.cartItems.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_bag_outlined, size: 70, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('سلتك فارغة حالياً!', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: widget.cartItems.length,
                itemBuilder: (context, index) {
                  final item = widget.cartItems[index];
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF0F172A),
                        child: Icon(item['icon'], color: const Color(0xFF14B8A6)),
                      ),
                      title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      subtitle: Text(item['price'], style: const TextStyle(color: Color(0xFF14B8A6), fontWeight: FontWeight.bold)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE11D48)),
                        onPressed: () => setState(() => widget.cartItems.removeAt(index)),
                      ),
                    ),
                  );
                },
              ),
        bottomNavigationBar: widget.cartItems.isEmpty
            ? null
            : Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -3))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'اكتب اسمك لتأكيد الطلب...',
                        prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF0F172A)),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الإجمالي الكلي:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                        Text('${_totalPrice.toStringAsFixed(0)} ر.س', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF14B8A6))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF14B8A6),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _isSubmitting ? null : _submitOrderToPhpApi,
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text('إتمام وحفظ الطلب', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

// 2. صفحة تفاصيل المنتج مع عرض الصورة الحقيقية
class ProductDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onAddToCart;

  const ProductDetailsScreen({super.key, required this.product, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    final imgPath = product['image_url'].toString().trim();

    Widget imageWidget;
    if (imgPath.startsWith('assets/')) {
      imageWidget = Image.asset(imgPath, fit: BoxFit.cover);
    } else if (imgPath.startsWith('http')) {
      imageWidget = Image.network(imgPath, fit: BoxFit.cover);
    } else {
      imageWidget = Icon(product['icon'], size: 90, color: const Color(0xFF0F172A));
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(product['name']),
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 220,
                    height: 220,
                    color: const Color(0xFFF1F5F9),
                    child: imageWidget,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(product['name'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)))),
                  Text(product['price'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF14B8A6))),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'منتج أصلي عالي الجودة مع ضمان شامل لمدة عامين وتوصيل سريع لجميع المناطق.',
                style: TextStyle(fontSize: 15, color: Colors.blueGrey, height: 1.6),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF14B8A6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    onAddToCart();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('إضافة للسلة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

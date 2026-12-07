import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_screens.dart';
import 'admin_dashboard.dart';
import 'product_card.dart';

void main() {
  runApp(const MarketingStoreApp());
}

class MarketingStoreApp extends StatelessWidget {
  const MarketingStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'متجر النخبة',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F172A)),
        useMaterial3: true,
      ),
      home: const StoreHomeScreen(),
    );
  }
}

class StoreHomeScreen extends StatefulWidget {
  const StoreHomeScreen({super.key});

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  String _selectedCategory = 'الكل';
  String _searchQuery = '';
  bool _isLoading = true;
  int _bannerIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, dynamic>> _cartItems = [];
  List<Map<String, dynamic>> _products = [];

  final List<String> _categories = ['الكل', 'إلكترونيات', 'ساعات', 'أزياء', 'عطور'];

  final List<Map<String, dynamic>> _banners = [
    {
      'title': 'تشكيلة الإلكترونيات الذكية',
      'subtitle': 'خصومات تصل إلى 35% لفترة محدودة',
      'colors': [const Color(0xFF0F172A), const Color(0xFF1E293B)],
      'icon': Icons.headphones_battery_rounded,
    },
    {
      'title': 'أناقة الساعات والعطور',
      'subtitle': 'توصيل مجاني وسريع لجميع الطلبات',
      'colors': [const Color(0xFF0D9488), const Color(0xFF0F172A)],
      'icon': Icons.diamond_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse('$baseApiUrl?action=products'));
      if (response.statusCode == 200 && mounted) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _products = data.map<Map<String, dynamic>>((row) {
            return {
              'id': row['id'],
              'name': row['NAME'] ?? row['name'] ?? '',
              'category': row['category'] ?? 'إلكترونيات',
              'raw_price': row['price'].toString(),
              'price': '${row['price']} ر.س',
              'image_url': row['image_url'] ?? '',
              'icon': Icons.shopping_bag_rounded,
              'color': const Color(0xFF0F172A),
            };
          }).toList();
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduct(int id) async {
    await http.post(
      Uri.parse('$baseApiUrl?action=delete_product'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id}),
    );
    _fetchProducts();
  }

  void _showProductFormDialog({Map<String, dynamic>? existingProduct}) {
    final isEdit = existingProduct != null;
    final nameCtrl = TextEditingController(text: isEdit ? existingProduct['name'] : '');
    final priceCtrl = TextEditingController(text: isEdit ? existingProduct['raw_price'] : '');
    final imageCtrl = TextEditingController(text: isEdit ? existingProduct['image_url'] : '');
    String selectedCat = isEdit ? existingProduct['category'] : 'إلكترونيات';

    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEdit ? 'تعديل بيانات المنتج' : 'إضافة منتج جديد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المنتج')),
                const SizedBox(height: 10),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعر (ر.س)')),
                const SizedBox(height: 10),
                TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'مسار الصورة (مثال: assets/images/phone.jpg)')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _categories.contains(selectedCat) && selectedCat != 'الكل' ? selectedCat : 'إلكترونيات',
                  items: ['إلكترونيات', 'ساعات', 'أزياء', 'عطور'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) => selectedCat = val ?? 'إلكترونيات',
                  decoration: const InputDecoration(labelText: 'التصنيف'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF14B8A6), foregroundColor: Colors.white),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || priceCtrl.text.trim().isEmpty) return;
                Navigator.pop(context);

                final action = isEdit ? 'update_product' : 'add_product';
                await http.post(
                  Uri.parse('$baseApiUrl?action=$action'),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({
                    if (isEdit) 'id': existingProduct['id'],
                    'name': nameCtrl.text.trim(),
                    'category': selectedCat,
                    'price': priceCtrl.text.trim(),
                    'image_url': imageCtrl.text.trim(),
                  }),
                );
                _fetchProducts();
              },
              child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة للمتجر'),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final filteredProducts = _products.where((p) {
      final matchesCategory = _selectedCategory == 'الكل' || p['category'] == _selectedCategory;
      final matchesSearch = p['name'].toString().toLowerCase().contains(_searchQuery.trim().toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          title: const Row(
            children: [
              CircleAvatar(backgroundColor: Color(0xFF0F172A), child: Icon(Icons.storefront_rounded, color: Color(0xFF14B8A6))),
              SizedBox(width: 10),
              Text('متجر النخبة', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 20)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'إضافة منتج',
              icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF0F172A), size: 26),
              onPressed: () => _showProductFormDialog(),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF0F172A), size: 28),
                  onPressed: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => CartScreen(cartItems: _cartItems)));
                    setState(() {});
                  },
                ),
                if (_cartItems.isNotEmpty)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(color: Color(0xFF14B8A6), shape: BoxShape.circle),
                      child: Text('${_cartItems.length}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _fetchProducts,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'ابحث عن منتج، ساعة، عطر...',
                          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0F172A)),
                          suffixIcon: const Icon(Icons.tune_rounded, color: Color(0xFF14B8A6)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 145,
                      child: PageView.builder(
                        itemCount: _banners.length,
                        onPageChanged: (i) => setState(() => _bannerIndex = i),
                        itemBuilder: (context, index) {
                          final b = _banners[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: b['colors'])),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(b['title'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 6),
                                      Text(b['subtitle'], style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Icon(b['icon'], size: 60, color: const Color(0xFF14B8A6).withValues(alpha: 0.4)),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _banners.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _bannerIndex == i ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _bannerIndex == i ? const Color(0xFF14B8A6) : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          final isSelected = cat == _selectedCategory;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: isSelected,
                            selectedColor: const Color(0xFF0F172A),
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF0F172A), fontWeight: FontWeight.bold),
                            onSelected: (_) => setState(() => _selectedCategory = cat),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisExtent: 285,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final item = filteredProducts[index];
                        return StoreProductCard(
                          item: item,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: item, onAddToCart: () => setState(() => _cartItems.add(item)))),
                          ),
                          onAddToCart: () => setState(() => _cartItems.add(item)),
                          onEdit: () => _showProductFormDialog(existingProduct: item),
                          onDelete: () => _deleteProduct(int.parse(item['id'].toString())),
                        );
                      },
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFF14B8A6).withValues(alpha: 0.15),
          selectedIndex: 0,
          onDestinationSelected: (index) async {
            if (index == 2) {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => CartScreen(cartItems: _cartItems)));
              setState(() {});
            } else if (index == 3) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
            }
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'الأقسام'),
            NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'السلة'),
            NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: 'الإدارة'),
          ],
        ),
      ),
    );
  }
}

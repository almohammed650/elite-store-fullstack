import 'package:flutter/material.dart';

class StoreProductCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const StoreProductCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onAddToCart,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final imgPath = item['image_url'].toString().trim();

    Widget imageWidget;
    if (imgPath.startsWith('assets/')) {
      imageWidget = Image.asset(imgPath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallbackIcon());
    } else if (imgPath.startsWith('http')) {
      imageWidget = Image.network(imgPath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallbackIcon());
    } else {
      imageWidget = _fallbackIcon();
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            // صورة المنتج المربعة + أزرار الإدارة المصغرة
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: imageWidget,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Row(
                      children: [
                        _miniBtn(Icons.edit_rounded, const Color(0xFF0F172A), onEdit),
                        const SizedBox(width: 4),
                        _miniBtn(Icons.delete_outline_rounded, const Color(0xFFE11D48), onDelete),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // اسم المنتج
            Text(
              item['name'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            // النجوم الذهبية الخمس
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
                Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
                Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
                Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
                Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
              ],
            ),
            const SizedBox(height: 4),
            // السعر
            Text(
              item['price'],
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334155), fontSize: 14),
            ),
            const SizedBox(height: 8),
            // زر إضافة للسلة التركوازي العريض
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF14B8A6),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onAddToCart,
                icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                label: const Text('إضافة للسلة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: Center(child: Icon(item['icon'], size: 46, color: const Color(0xFF0F172A))),
    );
  }

  Widget _miniBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}

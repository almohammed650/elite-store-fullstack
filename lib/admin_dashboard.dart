import 'package:flutter/material.dart';


class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // بيانات تجريبية للإحصائيات والطلبات (سنربطها بالـ API في الخطوة القادمة)
  final List<Map<String, dynamic>> _weeklySales = [
    {'day': 'السبت', 'amount': 1200.0, 'percent': 0.45},
    {'day': 'الأحد', 'amount': 1850.0, 'percent': 0.65},
    {'day': 'الإثنين', 'amount': 950.0, 'percent': 0.35},
    {'day': 'الثلاثاء', 'amount': 2400.0, 'percent': 0.85},
    {'day': 'الأربعاء', 'amount': 2800.0, 'percent': 1.0},
    {'day': 'الخميس', 'amount': 2100.0, 'percent': 0.75},
    {'day': 'الجمعة', 'amount': 1600.0, 'percent': 0.55},
  ];

  final List<Map<String, dynamic>> _recentOrders = [
    {'id': '#1045', 'customer': 'أحمد العتيبي', 'items': 'سماعة برو + ساعة ذكية', 'total': '749 ر.س', 'status': 'جديد'},
    {'id': '#1044', 'customer': 'سارة محمد', 'items': 'عطر شرقي فاخر', 'total': '320 ر.س', 'status': 'قيد التجهيز'},
    {'id': '#1043', 'customer': 'خالد الحربي', 'items': 'كاميرا رقمية مدمجة', 'total': '1,250 ر.س', 'status': 'مكتمل'},
    {'id': '#1042', 'customer': 'نورة القحطاني', 'items': 'حقيبة ظهر عصرية', 'total': '180 ر.س', 'status': 'مكتمل'},
  ];

  void _changeOrderStatus(int index) {
    const statuses = ['جديد', 'قيد التجهيز', 'تم الشحن', 'مكتمل'];
    final current = _recentOrders[index]['status'];
    final nextIndex = (statuses.indexOf(current) + 1) % statuses.length;
    setState(() {
      _recentOrders[index]['status'] = statuses[nextIndex];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          title: const Row(
            children: [
              Icon(Icons.dashboard_customize_rounded, color: Color(0xFF38BDF8)),
              SizedBox(width: 10),
              Text('لوحة تحكم المدير والإحصائيات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. بطاقات مؤشرات الأداء الرئيسية (KPI Cards)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 700 ? 4 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                _buildKpiCard('إجمالي المبيعات', '12,900 ر.س', '+18%', Icons.payments_rounded, const Color(0xFF4F46E5)),
                _buildKpiCard('الطلبات النشطة', '24 طلب', '+5 اليوم', Icons.shopping_cart_checkout_rounded, const Color(0xFF0D9488)),
                _buildKpiCard('العملاء الجدد', '148 عميل', '+12%', Icons.group_add_rounded, const Color(0xFFD97706)),
                _buildKpiCard('تنبيه المخزون', '3 منتجات', 'قاربت النفاد', Icons.inventory_2_rounded, const Color(0xFFE11D48)),
              ],
            ),
            const SizedBox(height: 20),
            // 2. الرسم البياني للمبيعات الأسبوعية (Custom Bar Chart)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('تحليل المبيعات الأسبوعي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      Chip(
                        label: Text('هذا الأسبوع', style: TextStyle(color: Color(0xFF4F46E5), fontWeight: FontWeight.bold, fontSize: 12)),
                        backgroundColor: Color(0xFFEEF2FF),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 160,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: _weeklySales.map((data) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${(data['amount'] as double).toInt()}', style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 500),
                              width: 28,
                              height: 100 * (data['percent'] as double),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFF4F46E5), Color(0xFF0D9488)],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(data['day'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. جدول إدارة الطلبات الحديثة
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('أحدث الطلبات (اضغط على الحالة لتحديثها)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _recentOrders.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final order = _recentOrders[index];
                      final status = order['status'];
                      final statusColor = status == 'مكتمل'
                          ? const Color(0xFF0D9488)
                          : status == 'جديد'
                              ? const Color(0xFFE11D48)
                              : const Color(0xFFD97706);

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFF1F5F9),
                          child: Text(order['id'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        ),
                        title: Text('${order['customer']} • ${order['total']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text(order['items'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        trailing: ActionChip(
                          label: Text(status, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          backgroundColor: statusColor,
                          onPressed: () => _changeOrderStatus(index),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, String badge, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 22),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(badge, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}

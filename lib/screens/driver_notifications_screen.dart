// lib/screens/driver_notifications_screen.dart
import 'package:flutter/material.dart';

class DriverNotificationsScreen extends StatefulWidget {
  const DriverNotificationsScreen({super.key});

  @override
  State<DriverNotificationsScreen> createState() => _DriverNotificationsScreenState();
}

class _DriverNotificationsScreenState extends State<DriverNotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        backgroundColor: Colors.yellow.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {},
            color: Colors.black,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          _buildNotificationCard(
            icon: Icons.delivery_dining,
            color: Colors.blue,
            title: 'طلب جديد',
            message: 'طلب جديد رقم #125 في منطقتك',
            time: 'منذ دقيقة',
            isNew: true,
            actions: [
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
                child: const Text('رفض'),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('قبول'),
              ),
            ],
          ),
          _buildNotificationCard(
            icon: Icons.check_circle,
            color: Colors.green,
            title: 'تم قبول طلبك',
            message: 'تم قبول طلبك رقم #123 بنجاح',
            time: 'منذ 5 دقائق',
            isNew: true,
          ),
          _buildNotificationCard(
            icon: Icons.star,
            color: Colors.yellow.shade700,
            title: 'تقييم جديد',
            message: 'قام محمد بتقييمك 5 نجوم',
            time: 'منذ 15 دقيقة',
            isNew: true,
          ),
          _buildNotificationCard(
            icon: Icons.payment,
            color: Colors.green,
            title: 'تم الدفع',
            message: 'تم إضافة 450 دج إلى محفظتك',
            time: 'منذ ساعة',
            isNew: false,
          ),
          _buildNotificationCard(
            icon: Icons.warning,
            color: Colors.orange,
            title: 'تذكير',
            message: 'لديك طلبات قيد التنفيذ',
            time: 'منذ 2 ساعة',
            isNew: false,
          ),
          _buildNotificationCard(
            icon: Icons.info,
            color: Colors.blue,
            title: 'تحديث التطبيق',
            message: 'تم تحديث التطبيق إلى الإصدار الجديد',
            time: 'منذ 5 ساعات',
            isNew: false,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required String time,
    required bool isNew,
    List<Widget>? actions,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isNew ? color.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isNew ? color : Colors.grey.shade200,
          width: isNew ? 1 : 1,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isNew ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                          Text(
                            time,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        message,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isNew)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
          if (actions != null)
            Padding(
              padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions,
              ),
            ),
        ],
      ),
    );
  }
}
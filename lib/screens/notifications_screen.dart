// lib/screens/notifications_screen.dart
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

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
            icon: Icons.check_circle,
            color: Colors.green,
            title: 'تم قبول طلبك',
            message: 'قام خالد بقبول طلبك رقم #123',
            time: 'منذ 5 دقائق',
            isNew: true,
          ),
          _buildNotificationCard(
            icon: Icons.delivery_dining,
            color: Colors.blue,
            title: 'السائق في الطريق',
            message: 'السائق قادم إليك، سيصل خلال 10 دقائق',
            time: 'منذ 15 دقيقة',
            isNew: true,
          ),
          _buildNotificationCard(
            icon: Icons.star,
            color: Colors.yellow.shade700,
            title: 'تقييم جديد',
            message: 'قيم تجربتك مع خالد',
            time: 'منذ ساعة',
            isNew: false,
          ),
          _buildNotificationCard(
            icon: Icons.local_offer,
            color: Colors.orange,
            title: 'عرض خاص',
            message: 'توصيل مجاني على أول طلب',
            time: 'منذ 2 ساعة',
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
  }) {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isNew ? color.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isNew ? color : Colors.grey.shade200,
            width: isNew ? 1 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 25),
            ),
            const SizedBox(width: 15),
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
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 14,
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
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
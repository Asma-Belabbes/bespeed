// lib/screens/waiting_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:beespeed/backend/services/firestore_service.dart';
import 'accepted_screen.dart';

class WaitingScreen extends StatefulWidget {
  final String orderId;
  const WaitingScreen({super.key, required this.orderId});

  @override
  State<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends State<WaitingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  Timer? _timer;
  int _searchTime = 0;
  StreamSubscription? _orderSubscription;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _rotationAnimation = Tween<double>(begin: 0, end: 1).animate(_animationController);
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _searchTime++;
      });
    });

    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    _orderSubscription = firestoreService.getOrderStream(widget.orderId).listen((order) {
      if (order != null && order.status == 'accepted') {
        _timer?.cancel();
        _orderSubscription?.cancel();
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => AcceptedScreen(orderId: widget.orderId, driverId: order.driverId ?? ''),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              var fade = FadeTransition(opacity: animation, child: child);
              var scale = ScaleTransition(scale: animation, child: fade);
              return scale;
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    _orderSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'انتظر قليلاً',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.yellow.shade700,
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),

            // Animation de recherche
            Center(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Cercles pulsants
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.yellow.shade700.withOpacity(0.1),
                        ),
                      ),
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.yellow.shade700.withOpacity(0.2),
                        ),
                      ),
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.yellow.shade700.withOpacity(0.3),
                        ),
                      ),
                      // Icône de recherche tournante
                      Transform.rotate(
                        angle: _rotationAnimation.value * 2 * 3.14,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.delivery_dining,
                              size: 40,
                              color: Colors.yellow.shade700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 40),

            // Texte de recherche
            const Text(
              'جاري البحث عن عامل توصيل...',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              '$_searchTime ثانية',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),

            const Spacer(),

            // Bouton d'annulation
            Padding(
              padding: const EdgeInsets.all(20),
              child: TextButton(
                onPressed: () async {
                  _timer?.cancel();
                  _orderSubscription?.cancel();
                  
                  final firestoreService = Provider.of<FirestoreService>(context, listen: false);
                  await firestoreService.updateOrderStatus(widget.orderId, 'cancelled');
                  
                  if (mounted) {
                    Navigator.pop(context);
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                  backgroundColor: Colors.red.withOpacity(0.1),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cancel_outlined),
                    SizedBox(width: 8),
                    Text(
                      'إلغاء الطلب',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
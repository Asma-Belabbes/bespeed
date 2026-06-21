import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beespeed/backend/services/firestore_service.dart';
import 'package:beespeed/backend/services/auth_service.dart';
import 'package:beespeed/backend/models/order_model.dart';
import 'package:beespeed/admin/users_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirestoreService _db = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<List<OrderModel>>(
                stream: _db.getAllOrders(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final orders = snapshot.data ?? [];
                  if (orders.isEmpty) return const Center(child: Text('No orders'));
                  return ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (ctx, i) {
                      final o = orders[i];
                      return Card(
                        child: ListTile(
                          title: Text('Order ${o.id} - ${o.status}'),
                          subtitle: Text(o.destinationAddress ?? 'No dest'),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'accept') {
                                await _db.updateOrderStatus(o.id!, 'accepted', driverId: auth.currentUser?.uid);
                              } else if (value == 'complete') {
                                await _db.updateOrderStatus(o.id!, 'completed');
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'accept', child: Text('Mark accepted')),
                              const PopupMenuItem(value: 'complete', child: Text('Mark completed')),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const Divider(),
            // Zones management
            SizedBox(
              height: 220,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _db.getZonesStream(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  final zones = snap.data ?? [];
                  if (zones.isEmpty) return const Center(child: Text('No zones'));
                  return ListView.separated(
                    itemCount: zones.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final z = zones[i];
                      final id = z['id'] as String;
                      final name = z['name'] ?? id;
                      final price = (z['price'] ?? 0).toString();
                      return ListTile(
                        title: Text('$name'),
                        subtitle: Text('Price: $price'),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () async {
                            final controller = TextEditingController(text: (z['price'] ?? '').toString());
                            final result = await showDialog<double?>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text('Edit price for $name'),
                                content: TextField(controller: controller, keyboardType: TextInputType.numberWithOptions(decimal: true)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                  TextButton(onPressed: () {
                                    final v = double.tryParse(controller.text);
                                    Navigator.pop(ctx, v);
                                  }, child: const Text('Save')),
                                ],
                              ),
                            );
                            if (result != null) {
                              await _db.setZonePrice(id, result);
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

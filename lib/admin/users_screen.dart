import 'package:flutter/material.dart';
import 'package:beespeed/backend/services/firestore_service.dart';
import 'package:beespeed/backend/models/user_model.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({Key? key}) : super(key: key);

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final FirestoreService _db = FirestoreService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'all';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(UserModel u) {
    final q = _searchQuery;
    if (q.isNotEmpty) {
      final inName = (u.fullName ?? '').toLowerCase().contains(q);
      final inPhone = u.phone.toLowerCase().contains(q);
      if (!(inName || inPhone)) return false;
    }
    if (_roleFilter != 'all' && u.role != _roleFilter) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search name or phone',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _roleFilter,
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All')),
                    DropdownMenuItem(value: 'client', child: Text('Client')),
                    DropdownMenuItem(value: 'driver', child: Text('Driver')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _roleFilter = v);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _roleFilter = 'all');
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _db.getUsersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final users = snapshot.data ?? [];
                final filtered = users.where(_matches).toList();
                if (filtered.isEmpty) return const Center(child: Text('No users'));
                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final u = filtered[i];
                    return ListTile(
                      title: Text(u.fullName ?? u.phone),
                      subtitle: Text('Role: ${u.role} • ${u.phone}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          await _db.updateUserRole(u.id, value);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'client', child: Text('Set client')),
                          PopupMenuItem(value: 'driver', child: Text('Set driver')),
                          PopupMenuItem(value: 'admin', child: Text('Set admin')),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

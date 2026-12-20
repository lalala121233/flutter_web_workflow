import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ReadScreen extends StatelessWidget {
  const ReadScreen({super.key});

  Future<List<Map<String, dynamic>>> _fetchUsers() async {
    final snapshot = await FirebaseDatabase.instance.ref('users').get();
    if (!snapshot.exists) return [];

    final data = snapshot.value;
    if (data is Map) {
      return data.entries.map((e) {
        final val = e.value;
        return {
          'id': e.key.toString(),
          if (val is Map) ...Map<String, dynamic>.from(val),
        };
      }).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Чтение из БД')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('Нет данных'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = item['name'] ??
                  item['email'] ??
                  item['title'] ??
                  item['login'] ??
                  item['id'];
              return ListTile(
                title: Text(title.toString()),
                subtitle: Text('ID: ${item['id']}'),
              );
            },
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../models/menu.dart';

class MenuDetailScreen extends StatelessWidget {
  final Menu menu;

  const MenuDetailScreen({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(menu.title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(menu.imageUrl,
              fit: BoxFit.cover, width: double.infinity, height: 250),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(menu.description, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

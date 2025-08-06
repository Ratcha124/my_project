import 'package:flutter/material.dart';
import '../../models/menu.dart';

class MenuCard extends StatelessWidget {
  final Menu menu;
  final VoidCallback onTap;

  const MenuCard({super.key, required this.menu, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: Image.network(menu.imageUrl,
            width: 50, height: 50, fit: BoxFit.cover),
        title: Text(menu.title),
        subtitle: Text(menu.description,
            maxLines: 2, overflow: TextOverflow.ellipsis),
        onTap: onTap,
      ),
    );
  }
}

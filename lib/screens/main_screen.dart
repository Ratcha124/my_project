import 'package:flutter/material.dart';
import 'package:my_new_app/screens/home_screen.dart';
import 'package:my_new_app/screens/recommended_recipes_screen.dart';
import 'package:my_new_app/screens/ingredient_list_screen.dart';
import 'package:my_new_app/screens/add_ingredient_screen.dart';
import 'package:my_new_app/screens/profile_screen.dart';
import 'package:my_new_app/screens/login_screen.dart';
import 'package:my_new_app/services/ingredient_service.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;
  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget get _currentScreen {
    if (_selectedIndex == 0) {
      return HomeScreen();
    } else if (_selectedIndex == 1) {
      return FutureBuilder<List<String>>(
        future: IngredientService().getIngredientNames(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("เกิดข้อผิดพลาด: ${snapshot.error}"));
          } else {
            final ingredients = snapshot.data ?? [];
            return RecommendedRecipesScreen(userIngredients: ingredients);
          }
        },
      );
    } else if (_selectedIndex == 2) {
      return IngredientListScreen();
    } else if (_selectedIndex == 3) {
      return AddIngredientScreen();
    } else if (_selectedIndex == 4) {
      return ProfileScreen();
    } else {
      return Center(child: Text("หน้าที่เลือกไม่ถูกต้อง"));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Healthy Food App"),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: _currentScreen,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "สูตรอาหาร"),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "ดูวัตถุดิบ"),
          BottomNavigationBarItem(
              icon: Icon(Icons.add), label: "เพิ่มวัตถุดิบ"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "โปรไฟล์"),
        ],
      ),
    );
  }
}

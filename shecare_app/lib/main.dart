import 'package:flutter/material.dart';
import 'trackerscreen.dart'; // Ensure your file is named exactly this
import 'articlescreen.dart';

void main() {
  runApp(const SheCareApp());
}

class SheCareApp extends StatelessWidget {
  const SheCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SheCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[100], 
      ),
      // DEFAULTING TO JUNIOR MODE FOR TESTING (isJuniorMode: true)
      // Later, this will come from the Onboarding Screen.
      home: const MainNavigationScreen(isJuniorMode: true),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final bool isJuniorMode;

  const MainNavigationScreen({super.key, this.isJuniorMode = true});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 2; // Start at index 2 (The Tracker) so you see the design immediately

  // We declare the list of screens here
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      // Index 0: The new Article Screen
      const ArticleScreen(), 
      
      const Center(child: Text("Consultation Dashboard", style: TextStyle(fontSize: 18))),
      
      // Index 2: Your Tracker Screen
      TrackerScreen(isJuniorMode: widget.isJuniorMode), 
      
      const Center(child: Text("Partner / Community", style: TextStyle(fontSize: 18))),
      const Center(child: Text("Chat Support", style: TextStyle(fontSize: 18))),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // We wrap the body in a SafeArea to avoid notch issues on newer iPhones
      body: _screens[_selectedIndex],
      
      floatingActionButton: SizedBox(
        height: 70, 
        width: 70,
        child: FloatingActionButton(
          onPressed: () => _onItemTapped(2), // Go to Tracker
          elevation: 4.0,
          backgroundColor: const Color(0xFF6A5AE0),
          shape: const CircleBorder(), 
          child: const Icon(Icons.calendar_month_outlined, size: 32, color: Colors.white),
        ),
      ),
      
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF1E1E1E), 
        shape: const CircularNotchedRectangle(), 
        notchMargin: 10.0, 
        height: 75,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNavItem(icon: Icons.newspaper_outlined, label: "Article", index: 0),
                _buildNavItem(icon: Icons.person_search_outlined, label: "Consultation", index: 1),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNavItem(icon: Icons.people_outline, label: "Partner", index: 3),
                _buildNavItem(icon: Icons.chat_bubble_outline, label: "Chat", index: 4),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
    bool isSelected = _selectedIndex == index;
    return MaterialButton(
      minWidth: 40,
      onPressed: () => _onItemTapped(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF536DFE) : Colors.grey,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF536DFE) : Colors.grey,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
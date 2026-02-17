import 'package:flutter/material.dart';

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
        // Using the dark theme for the bottom bar context
        scaffoldBackgroundColor: Colors.grey[100], 
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Current active index
  int _selectedIndex = 0;

  // Screens corresponding to the tabs
  // 0: Article, 1: Consultation, 2: Tracker (FAB), 3: Partner, 4: Chat
  final List<Widget> _screens = [
    const Center(child: Text("Article / Education Feed", style: TextStyle(fontSize: 18))), // 
    const Center(child: Text("Consultation Dashboard", style: TextStyle(fontSize: 18))),   // 
    const Center(child: Text("Calendar & Tracking (Central)", style: TextStyle(fontSize: 18))), // 
    const Center(child: Text("Partner / Community", style: TextStyle(fontSize: 18))),      // 
    const Center(child: Text("Chat Support", style: TextStyle(fontSize: 18))),
  ];

  // Function to handle tab updates
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The body shows the selected screen
      body: _screens[_selectedIndex],
      
      // The Central Floating Action Button (Calendar/Tracker)
      floatingActionButton: SizedBox(
        height: 70, // Slightly larger to match design
        width: 70,
        child: FloatingActionButton(
          onPressed: () {
            // Set index to 2 (Central Tracker)
            _onItemTapped(2);
          },
          elevation: 4.0,
          backgroundColor: const Color(0xFF6A5AE0), // Purple color from design
          shape: const CircleBorder(), 
          child: const Icon(Icons.calendar_month_outlined, size: 32, color: Colors.white),
        ),
      ),
      
      // Dock the FAB in the center of the bottom bar
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      // The Custom Bottom Navigation Bar
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF1E1E1E), // Dark background from design
        shape: const CircularNotchedRectangle(), // Creates the notch for FAB
        notchMargin: 10.0, // Space between FAB and Bar
        height: 75,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            // Left Side Items
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNavItem(
                  icon: Icons.newspaper_outlined, 
                  label: "Article", 
                  index: 0
                ),
                _buildNavItem(
                  icon: Icons.person_search_outlined, // Icon for Doctor/Consult
                  label: "Consultation", 
                  index: 1
                ),
              ],
            ),

            // Right Side Items
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNavItem(
                  icon: Icons.people_outline, 
                  label: "Partner", 
                  index: 3 // Note: Index 2 is skipped (FAB)
                ),
                _buildNavItem(
                  icon: Icons.chat_bubble_outline, 
                  label: "Chat", 
                  index: 4
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build each navigation item
  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
    // Check if this item is selected
    bool isSelected = _selectedIndex == index;
    
    return MaterialButton(
      minWidth: 40,
      onPressed: () => _onItemTapped(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF536DFE) : Colors.grey, // Blue if selected, Grey if not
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
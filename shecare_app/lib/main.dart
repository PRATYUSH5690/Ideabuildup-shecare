import 'package:flutter/material.dart';
import 'package:shecare_app/features/tracking/trackerscreen.dart'; 
import 'package:shecare_app/features/education/articlescreen.dart'; 
import 'package:shecare_app/features/consultation/consult.dart';       
import 'package:shecare_app/features/onboarding/login.dart';
import 'package:shecare_app/features/community/chat.dart';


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
        // Using a soft white/grey background for the whole app
        scaffoldBackgroundColor: const Color(0xFFF5F5F5), 
        useMaterial3: true,
      ),
      // CHANGED: Start with LoginScreen. 
      // The flow is: Login -> Onboarding -> MainNavigationScreen
      home: const LoginScreen(), 
    );
  }
}

// ==========================================
// MAIN NAVIGATION (Bottom Tabs)
// ==========================================
class MainNavigationScreen extends StatefulWidget {
  final bool isJuniorMode;

  const MainNavigationScreen({super.key, this.isJuniorMode = true});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Start at index 2 (The Tracker/Home) as per your design requirement
  int _selectedIndex = 2; 

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      // Index 0: Article Screen
      const ArticleScreen(), 
      
      // Index 1: Consultation Panel
      const ConsultationPanel(),
      
      // Index 2: Tracker Screen (Home) - Passing the mode
      TrackerScreen(isJuniorMode: widget.isJuniorMode), 
      
      // Index 3: Partner (Placeholder)
      const Center(child: Text("Partner / Community", style: TextStyle(fontSize: 18, color: Colors.grey))),
      
      // Index 4: Chat (Placeholder)
      // We will replace this in the next phase!
      const ChatScreen(),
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
      // The body switches based on the selected index
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      
      // Floating Action Button (The Central Tracker)
      floatingActionButton: SizedBox(
        height: 70, 
        width: 70,
        child: FloatingActionButton(
          onPressed: () => _onItemTapped(2), // Always goes to Tracker
          elevation: 4.0,
          backgroundColor: const Color(0xFF6A5AE0), // SheCare Purple
          shape: const CircleBorder(), 
          child: const Icon(Icons.calendar_month_outlined, size: 32, color: Colors.white),
        ),
      ),
      
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      // Custom Bottom Navigation Bar
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF1E1E1E), // Dark Footer
        shape: const CircularNotchedRectangle(), 
        notchMargin: 8.0, 
        height: 80, // Slightly taller to accommodate labels
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            // Left Side Icons
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildNavItem(icon: Icons.newspaper_outlined, label: "Article", index: 0),
                const SizedBox(width: 15), // Spacing between items
                _buildNavItem(icon: Icons.person_search_outlined, label: "Consultation", index: 1),
              ],
            ),
            
            // Right Side Icons
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildNavItem(icon: Icons.people_outline, label: "Partner", index: 3),
                const SizedBox(width: 15), // Spacing between items
                _buildNavItem(icon: Icons.chat_bubble_outline, label: "Chat", index: 4),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build navigation items
  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
    bool isSelected = _selectedIndex == index;
    
    return MaterialButton(
      minWidth: 40,
      onPressed: () => _onItemTapped(index),
      padding: EdgeInsets.zero, // Remove default padding for tighter fit
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Wrap content height
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF536DFE) : Colors.grey,
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF536DFE) : Colors.grey,
              fontSize: 11, // Slightly smaller text for better fit
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
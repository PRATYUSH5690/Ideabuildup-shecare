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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF48FB1),
          brightness: Brightness.dark,
          primary: const Color(0xFFF48FB1),
          secondary: const Color(0xFF26A69A),
        ),
        useMaterial3: true,
      ),
      home: const OnboardingScreen(),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final TextEditingController _ageController;

  @override
  void initState() {
    super.initState();
    _ageController = TextEditingController();
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  void _verifyAgeAndNavigate() {
    int? age = int.tryParse(_ageController.text);
   
    if (age == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter a valid age")));
      return;
    }

    if (age >= 13 && age <= 17) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const JuniorHomeScreen()),
      );
    } else if (age >= 18) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdultHomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("SheCare is designed for ages 13 and above."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.female, size: 100, color: Color(0xFFF48FB1)),
            const Text(
              "SheCare",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Your confidential health partner",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 50),
            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "How old are you?",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _verifyAgeAndNavigate,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Enter"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Placeholder for Junior Mode ---
class JuniorHomeScreen extends StatelessWidget {
  const JuniorHomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SheCare Junior"),
        backgroundColor: const Color(0xFFA5D6A7),
      ),
      body: const Center(child: Text("Safe Space for Teens")),
    );
  }
}

// --- UPDATED ADULT MODE WITH CUSTOM NAVIGATION ---
class AdultHomeScreen extends StatefulWidget {
  const AdultHomeScreen({super.key});

  @override
  State<AdultHomeScreen> createState() => _AdultHomeScreenState();
}

class _AdultHomeScreenState extends State<AdultHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allows the body to go behind the curved navbar
      appBar: AppBar(
        title: const Text("SheCare Adult Suite"),
        backgroundColor: const Color(0xFFF48FB1),
      ),
      body: Center(
        child: Text(
          "Page Index: $_selectedIndex",
          style: const TextStyle(fontSize: 24),
        ),
      ),

      // Floating Center Button (Store Icon)
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        height: 65,
        width: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF673AB7).withOpacity(0.5),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {},
          backgroundColor: const Color(0xFF673AB7), // Deep Purple from Figma
          elevation: 0,
          shape: const CircleBorder(),
          child: const Icon(
            Icons.storefront_outlined,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),

      // Custom Bottom Bar
      bottomNavigationBar: BottomAppBar(
        color: Colors.white, // Matches the Figma background
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // Left Icons
              Row(
                children: [
                  _buildIcon(Icons.home_filled, "Home", 0),
                  const SizedBox(width: 15),
                  _buildIcon(Icons.search, "Search", 1),
                ],
              ),
              // Right Icons
              Row(
                children: [
                  _buildIcon(Icons.shopping_basket_outlined, "Cart", 2),
                  const SizedBox(width: 15),
                  _buildIcon(Icons.person_outline, "Profile", 3),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    Color color = isSelected ? const Color(0xFF3F51B5) : Colors.grey.shade400;

    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            Text(label, style: TextStyle(color: color, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

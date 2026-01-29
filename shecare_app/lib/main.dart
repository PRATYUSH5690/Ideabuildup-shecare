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
        // Using the "Trust-inducing" Pinks/Teals from your specs
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF48FB1), // Soft Pink
          primary: const Color(0xFFF48FB1),
          secondary: const Color(0xFF26A69A), // Teal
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
  final TextEditingController _ageController = TextEditingController();

  void _verifyAgeAndNavigate() {
    int? age = int.tryParse(_ageController.text);

    if (age == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter a valid age")));
      return;
    }

    // Applying logic: Junior (13-17) vs Adult (18+)
    if (age >= 13 && age <= 17) {
      _navigateTo(const JuniorHomeScreen());
    } else if (age >= 18) {
      _navigateTo(const AdultHomeScreen());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("SheCare is designed for ages 13 and above."),
        ),
      );
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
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
              child: const Text("Enter SheCare"),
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
        backgroundColor: Colors.lightBlue[100],
      ),
      body: const Center(
        child: Text("Safe Space for Teens: Hygiene & Period Tips"),
      ),
    );
  }
}

// --- Placeholder for Adult Mode ---
class AdultHomeScreen extends StatelessWidget {
  const AdultHomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SheCare Adult Suite"),
        backgroundColor: const Color(0xFFF48FB1),
      ),
      body: const Center(
        child: Text("Health Suite: Fertility, Pregnancy & Doctors"),
      ),
    );
  }
}

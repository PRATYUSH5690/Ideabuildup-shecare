import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shecare_app/main.dart'; // Import to navigate to the Main App after onboarding
import 'package:shecare_app/features/profile/user_profile_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  DateTime? _selectedDate;
  final TextEditingController _dateController = TextEditingController();

  // Function to show the Date Picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 13)), // Default to 13 years ago
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6A5AE0), // SheCare Purple
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  // Core Logic: Calculate Age and Determine Mode
  void _submitData() async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your Date of Birth')),
      );
      return;
    }

    // 1. Calculate Age
    final DateTime now = DateTime.now();
    int age = now.year - _selectedDate!.year;
    if (now.month < _selectedDate!.month ||
        (now.month == _selectedDate!.month && now.day < _selectedDate!.day)) {
      age--;
    }

    // 2. Determine Mode (Junior vs Adult)
    // Junior: 13-17, Adult: 18+
    bool isJunior = false;
    
    if (age < 13) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('SheCare is designed for users aged 13+')),
      );
      return; 
    } else if (age >= 13 && age < 18) {
      isJunior = true; // Junior Mode
    } else {
      isJunior = false; // Adult Mode
    }

    // 3. Save Data (Persistence)
    // We save this so the app remembers the mode next time.
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isJunior', isJunior);
    await prefs.setBool('onboardingComplete', true);

    // Also persist the DOB as part of the user's profile
    await UserProfileService.update(dateOfBirth: _selectedDate);

    // 4. Navigate to Home
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(isJuniorMode: isJunior),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Logo or Header
            const Icon(Icons.favorite, size: 80, color: Color(0xFF6A5AE0)),
            const SizedBox(height: 20),
            const Text(
              "Welcome to SheCare",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            const Text(
              "Your personalized health companion.\nTo get started, we need your age.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 40),

            // Date Input
            TextField(
              controller: _dateController,
              readOnly: true, // Prevent manual typing
              onTap: () => _selectDate(context),
              decoration: InputDecoration(
                labelText: "Date of Birth",
                hintText: "DD/MM/YYYY",
                suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF6A5AE0)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 30),

            // Continue Button
            ElevatedButton(
              onPressed: _submitData,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A5AE0),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                "Continue",
                style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
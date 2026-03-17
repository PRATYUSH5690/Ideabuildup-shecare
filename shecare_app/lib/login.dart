import 'package:flutter/material.dart';
import 'onboarding.dart'; // We will navigate here after login

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers to capture user input
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  // State to toggle between Phone Input and OTP Input
  bool _isOtpSent = false;

  // --- LOGIC: SIMULATE OTP SENDING ---
  void _sendOtp() {
    if (_phoneController.text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid 10-digit number")),
      );
      return;
    }
    
    // Simulate API delay
    setState(() {
      _isOtpSent = true;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("OTP sent: 1234 (Simulated)")),
    );
  }

  // --- LOGIC: VERIFY OTP ---
  void _verifyOtp() {
    // For testing, we accept any 4-digit OTP or specifically "1234"
    if (_otpController.text.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the 4-digit OTP")),
      );
      return;
    }

    // Success! Navigate to Onboarding to check Age/Mode
    // Replacement use karte hain taaki user back press karke wapas login pe na aaye
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dimensions for responsive design
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: size.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. LOGO & BRANDING
                Center(
                  child: Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A5AE0).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite, size: 50, color: Color(0xFF6A5AE0)),
                  ),
                ),
                const SizedBox(height: 30),
                
                Text(
                  _isOtpSent ? "Verification" : "Welcome Back",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _isOtpSent 
                      ? "Enter the code sent to +91 ${_phoneController.text}" 
                      : "Please enter your mobile number to log in or sign up securely.",
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 40),

                // 2. INPUT FIELDS (Switches based on state)
                if (!_isOtpSent) ...[
                  // PHONE INPUT
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.phone_android, color: Color(0xFF6A5AE0)),
                      prefixText: "+91 ",
                      labelText: "Mobile Number",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      counterText: "", // Hides the 0/10 counter
                    ),
                  ),
                ] else ...[
                  // OTP INPUT
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: "OTP",
                      hintText: "----",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      counterText: "",
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                // 3. ACTION BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isOtpSent ? _verifyOtp : _sendOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6A5AE0), // SheCare Purple
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      _isOtpSent ? "Verify & Login" : "Get OTP",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // 4. Back to Phone logic (if OTP is shown)
                if (_isOtpSent)
                  Center(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _isOtpSent = false;
                          _otpController.clear();
                        });
                      },
                      child: const Text("Change Phone Number", style: TextStyle(color: Colors.grey)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
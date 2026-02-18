import 'package:flutter/material.dart';

// --- DATA MODEL ---
class Doctor {
  final String name;
  final String specialty;
  final String experience;
  final double rating;
  final int reviews;
  final String imageAsset;

  Doctor({
    required this.name,
    required this.specialty,
    required this.experience,
    required this.rating,
    required this.reviews,
    required this.imageAsset,
  });
}

// --- MAIN ENTRY POINT ---
class ConsultationPanel extends StatelessWidget {
  const ConsultationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const DoctorListScreen();
  }
}

// ==========================================
// SCREEN 1: DOCTOR LIST (Fixed Scroll Controller)
// ==========================================
class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  // 1. Create a dedicated ScrollController
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    // 2. Always dispose controllers to free memory
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mock Data
    final List<Doctor> doctors = List.generate(
      8,
      (index) => Doctor(
        name: index % 2 == 0 ? "Dr. Alexander Bennett" : "Dr. Sarah Sharma",
        specialty: index % 2 == 0 ? "Dermato-Genetics" : "Gynecologist (OB-GYN)",
        experience: "${8 + index} Years",
        rating: 4.8,
        reviews: 40 + (index * 5),
        imageAsset: "assets/doctor_placeholder.png",
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildCustomAppBar(),
            Expanded(
              child: RawScrollbar(
                controller: _scrollController, // 3. Link Controller to Scrollbar
                thumbColor: const Color(0xFF6A5AE0),
                radius: const Radius.circular(20),
                thickness: 6,
                thumbVisibility: true, 
                child: ListView.builder(
                  controller: _scrollController, // 4. Link Controller to ListView
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: doctors.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    return _buildDoctorCard(context, doctors[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1E),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.menu, color: Colors.white),
          const Text(
            "Specialists",
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Container(
            height: 40,
            width: 40,
            decoration: const BoxDecoration(color: Color(0xFF6A5AE0), shape: BoxShape.circle),
            child: const Icon(Icons.person, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(BuildContext context, Doctor doctor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFD6E4FF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, size: 40, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2B4CDE)),
                ),
                Text(
                  doctor.specialty,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DoctorDetailScreen(doctor: doctor)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B4CDE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Info",
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: const [
              Icon(Icons.calendar_today_outlined, size: 20, color: Colors.black45),
              SizedBox(height: 12),
              Icon(Icons.favorite_border, size: 20, color: Colors.black45),
            ],
          )
        ],
      ),
    );
  }
}

// ==========================================
// SCREEN 2: DOCTOR DETAILS (Keep this as it was)
// ==========================================
class DoctorDetailScreen extends StatelessWidget {
  final Doctor doctor;
  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    // ... (This part of the code remains the same as provided before)
    // If you need the full code block for this again, let me know!
    // For brevity, I'm assuming you kept the DoctorDetailScreen and VideoConsultationScreen classes below.
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Top Section (Blue Card)
            Container(
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 30), 
              decoration: BoxDecoration(
                color: const Color(0xFFD6E4FF),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey[300],
                        child: const Icon(Icons.person, size: 60, color: Colors.white),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBadge(Icons.verified, "${doctor.experience} experience"),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2B4CDE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                "Focus: Hormonal wellness, reproductive health, and patient guidance.",
                                style: TextStyle(color: Colors.white, fontSize: 11, height: 1.2),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF2B4CDE))),
                        Text(doctor.specialty, style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(Icons.star, "${doctor.rating}"),
                      _buildStatItem(Icons.chat_bubble, "${doctor.reviews}"),
                      _buildStatItem(Icons.access_time, "9AM - 5PM"),
                    ],
                  ),
                ],
              ),
            ),

            // 2. Info Section
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Profile", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2B4CDE))),
                  const SizedBox(height: 10),
                  Text(
                    "Dr. Sharma combines advanced medical knowledge with a compassionate, patient-first approach. Dedicated to empowering women through clear communication.",
                    style: TextStyle(color: Colors.grey[600], height: 1.5),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Color(0xFF2B4CDE)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text("Back", style: TextStyle(color: Color(0xFF2B4CDE))),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _showConsentDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0091EA),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            elevation: 5,
                          ),
                          child: const Text("Consult", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConsentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Share Health Data?"),
        content: const Text(
          "To provide the best care, do you consent to share your recent cycle history and symptom logs with the doctor for this session?",
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); 
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const VideoConsultationScreen()),
              );
            },
            child: const Text("Yes, Share", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF2B4CDE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF2B4CDE)),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2B4CDE))),
        ],
      ),
    );
  }
}

// ==========================================
// SCREEN 3: VIDEO CONSULTATION (No changes here)
// ==========================================
class VideoConsultationScreen extends StatelessWidget {
  const VideoConsultationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E), 
      body: Stack(
        children: [
          Center(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.blueGrey[900],
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.person, size: 100, color: Colors.white24),
                  SizedBox(height: 10),
                  Text("Connecting to Dr. Alexander...", style: TextStyle(color: Colors.white54)),
                ],
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.lock, color: Colors.greenAccent, size: 14),
                      SizedBox(width: 6),
                      Text("End-to-End Encrypted", style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A5AE0).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.sync, color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Text("Data Synced", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 120,
            right: 20,
            child: Container(
              width: 100,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Center(child: Icon(Icons.face, color: Colors.white, size: 40)),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2E),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildControlBtn(Icons.mic_off, Colors.white24),
                  _buildControlBtn(Icons.videocam_off, Colors.white24),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.redAccent, blurRadius: 10)],
                      ),
                      child: const Icon(Icons.call_end, color: Colors.white, size: 28),
                    ),
                  ),
                  _buildControlBtn(Icons.chat_bubble, Colors.white24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBtn(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}
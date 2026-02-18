import 'package:flutter/material.dart';
import 'profile.dart'; // <--- IMPORTANT: Import the Profile Screen here

class TrackerScreen extends StatefulWidget {
  final bool isJuniorMode;

  const TrackerScreen({super.key, required this.isJuniorMode});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  // State to track which date is selected in the horizontal strip
  int _selectedDayIndex = 0; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      body: Column(
        children: [
          // 1. THE HEADER SECTION (Fixed Top)
          _buildHeaderSection(),

          // 2. THE BODY SECTION (Scrollable Bottom)
          Expanded(
            child: _buildBodyContent(),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: The Purple Header with Calendar ---
  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: BoxDecoration(
        color: const Color(0xFF884371), // Plum Color
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // --- UPDATED NAVIGATION ROW ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                onPressed: () {
                  // Drawer logic can go here later
                },
              ),
              
              // --- AVATAR BUTTON (Connects to Profile) ---
              GestureDetector(
                onTap: () {
                  // Navigate to Profile Screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A5AE0), // SheCare Purple accent
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.person, color: Colors.white),
                ),
              )
            ],
          ),
          
          const SizedBox(height: 20),

          // THE SCROLLABLE CALENDAR STRIP
          _buildCalendarStrip(),

          const SizedBox(height: 30),

          // Big Countdown
          const Text(
            "15",
            style: TextStyle(
              fontSize: 90, 
              color: Colors.white,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
          ),
          const Text(
            "Days to Period",
            style: TextStyle(
              fontSize: 18,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: The Horizontal Scrollable Calendar ---
  Widget _buildCalendarStrip() {
    return SizedBox(
      height: 60, 
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 30, 
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          bool isSelected = index == _selectedDayIndex;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDayIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 50,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected 
                    ? const Color(0xFFEBCFCE) // Active
                    : const Color(0xFFEBCFCE).withOpacity(0.5), // Inactive
                borderRadius: BorderRadius.circular(16),
                border: isSelected 
                    ? Border.all(color: Colors.white, width: 2) 
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                "${index + 1}", 
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black87 : Colors.white.withOpacity(0.6),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- WIDGET: The Body Content (Predictions/Stats) ---
  Widget _buildBodyContent() {
    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        const Text(
          "Prediction",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),
        
        // Info Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F1FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.spa, color: Color(0xFF6A5AE0)),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isJuniorMode ? "School Tips" : "Fertility Status",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.isJuniorMode 
                        ? "Pack an extra pad today just in case!" 
                        : "Low chance of pregnancy today.",
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
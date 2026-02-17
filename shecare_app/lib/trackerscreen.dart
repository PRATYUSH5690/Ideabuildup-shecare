import 'package:flutter/material.dart';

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
          // Top Bar (Menu & Dot)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                onPressed: () {
                  // TODO: Open Drawer logic
                },
              ),
              Container(
                height: 12,
                width: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFF6A5AE0),
                  shape: BoxShape.circle,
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
      height: 60, // Fixed height ensures the ListView knows its constraints
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 30, // Mocking 30 days
        physics: const BouncingScrollPhysics(), // iOS style bounce effect
        itemBuilder: (context, index) {
          // Check if this specific index is selected
          bool isSelected = index == _selectedDayIndex;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDayIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200), // Smooth selection animation
              width: 50,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                // The dusty pink color
                color: isSelected 
                    ? const Color(0xFFEBCFCE) // Active color
                    : const Color(0xFFEBCFCE).withOpacity(0.5), // Inactive color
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
                    // Logic to show different text based on Junior/Adult mode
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
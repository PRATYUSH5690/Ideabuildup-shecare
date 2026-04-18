import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'video_token_service.dart';
import 'package:shecare_app/core/services/app_config.dart';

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
// SCREEN 3: VIDEO CONSULTATION (Agora Integration)
// ==========================================
class VideoConsultationScreen extends StatefulWidget {
  final String? doctorName;
  
  const VideoConsultationScreen({
    super.key,
    this.doctorName = "Dr. Alexander",
  });

  @override
  State<VideoConsultationScreen> createState() => _VideoConsultationScreenState();
}

class _VideoConsultationScreenState extends State<VideoConsultationScreen> {
  RtcEngine? _engine;
  bool _isJoined = false;
  bool _isMuted = false;
  bool _isCameraOff = false;
  int? _remoteUid;
  String _statusMessage = "Initializing...";
  bool _isLoading = true;
  String _channelName = '';  // Store channel name for remote video rendering
  
  @override
  void initState() {
    super.initState();
    _initializeAgora();
  }
  
  @override
  void dispose() {
    _leaveChannel();
    super.dispose();
  }
  
  Future<void> _initializeAgora() async {
    try {
      setState(() {
        _statusMessage = "Requesting permissions...";
      });
      
      // Request camera and microphone permissions
      await [Permission.camera, Permission.microphone].request();
      
      setState(() {
        _statusMessage = "Fetching token...";
      });
      
      // Generate a unique channel name based on current time
      final channelName = "consultation-${DateTime.now().millisecondsSinceEpoch}";
      final uid = DateTime.now().millisecondsSinceEpoch % 100000;
      
      // Fetch token from server
      final tokenData = await VideoTokenService.getToken(
        channelName: channelName,
        uid: uid,
      );
      
      // Store App ID for future use
      AppConfig.agoraAppId = tokenData['appId'];
      
      setState(() {
        _statusMessage = "Initializing video engine...";
      });
      
      // Initialize Agora engine
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(RtcEngineContext(
        appId: tokenData['appId'],
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ));
      
      // Register event handlers
      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            setState(() {
              _isJoined = true;
              _statusMessage = "Connected - Waiting for doctor...";
              _isLoading = false;
            });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            setState(() {
              _remoteUid = remoteUid;
              _statusMessage = "Doctor joined";
            });
          },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            setState(() {
              _remoteUid = null;
              _statusMessage = "Doctor left the call";
            });
          },
          onError: (ErrorCodeType err, String msg) {
            setState(() {
              _statusMessage = "Error: $msg";
              _isLoading = false;
            });
          },
        ),
      );
      
      // Enable video
      await _engine!.enableVideo();
      await _engine!.startPreview();
      
      setState(() {
        _statusMessage = "Joining consultation...";
        _channelName = tokenData['channel'];  // Store channel name
      });
      
      // Join channel with token
      await _engine!.joinChannel(
        token: tokenData['token'],
        channelId: tokenData['channel'],
        uid: tokenData['uid'],
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );
      
    } catch (e) {
      setState(() {
        _statusMessage = "Error: ${e.toString()}";
        _isLoading = false;
      });
      
      // Show error dialog
      if (mounted) {
        _showErrorDialog(e.toString());
      }
    }
  }
  
  Future<void> _leaveChannel() async {
    await _engine?.leaveChannel();
    await _engine?.release();
    _engine = null;
  }
  
  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _engine?.muteLocalAudioStream(_isMuted);
  }
  
  void _toggleCamera() {
    setState(() {
      _isCameraOff = !_isCameraOff;
    });
    _engine?.muteLocalVideoStream(_isCameraOff);
  }
  
  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Connection Error"),
        content: Text(
          "Failed to connect to video consultation:\n\n$error\n\n"
          "Please ensure:\n"
          "1. The token server is running\n"
          "2. Network connection is available\n"
          "3. Camera and microphone permissions are granted",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E), 
      body: Stack(
        children: [
          // Remote video (doctor's view)
          if (_remoteUid != null && _engine != null)
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: AgoraVideoView(
                controller: VideoViewController.remote(
                  rtcEngine: _engine!,
                  canvas: VideoCanvas(uid: _remoteUid),
                  connection: RtcConnection(channelId: _channelName),
                ),
              ),
            )
          else
            Center(
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.blueGrey[900],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isLoading)
                      const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    else
                      const Icon(Icons.person, size: 100, color: Colors.white24),
                    const SizedBox(height: 20),
                    Text(
                      _statusMessage,
                      style: const TextStyle(color: Colors.white54),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          
          // Status indicators at top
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
                    color: Colors.black.withValues(alpha: 0.6),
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
                    color: (_isJoined ? const Color(0xFF6A5AE0) : Colors.grey).withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isJoined ? Icons.check_circle : Icons.sync,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isJoined ? "Connected" : "Connecting...",
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Local video preview (user's camera)
          if (_engine != null && !_isCameraOff)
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
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: _engine!,
                      canvas: const VideoCanvas(uid: 0),
                    ),
                  ),
                ),
              ),
            )
          else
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
                child: const Center(
                  child: Icon(Icons.videocam_off, color: Colors.white, size: 40),
                ),
              ),
            ),
          
          // Control buttons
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
                  _buildControlBtn(
                    _isMuted ? Icons.mic_off : Icons.mic,
                    _isMuted ? Colors.redAccent : Colors.white24,
                    _toggleMute,
                  ),
                  _buildControlBtn(
                    _isCameraOff ? Icons.videocam_off : Icons.videocam,
                    _isCameraOff ? Colors.redAccent : Colors.white24,
                    _toggleCamera,
                  ),
                  GestureDetector(
                    onTap: () {
                      _leaveChannel();
                      Navigator.pop(context);
                    },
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
                  _buildControlBtn(
                    Icons.chat_bubble,
                    Colors.white24,
                    () {
                      // TODO: Implement chat feature
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
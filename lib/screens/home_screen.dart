import 'package:eco_mate/screens/recent_activity_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lucide_icons/lucide_icons.dart';

// 📦 Screens
import 'profile_screen.dart';
import 'waste_scan_screen.dart';
import 'chatbot_screen.dart';
import 'eco_progress_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        var userData = snapshot.data!.data() as Map<String, dynamic>;
        int ecoScore = userData['ecoScore'] ?? 0;
        String name = userData['name'] ?? 'Eco Warrior';
        String level = ecoScore <= 20
            ? 'Beginner'
            : (ecoScore <= 50 ? 'Eco Friendly' : 'Eco Champion');
        double progress = (ecoScore % 50) / 50;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F7F6), // Clean Grey-White Bg
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1️⃣ Header & Score Card Stack
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Green Background
                    Container(
                      height: 260,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Welcome back,",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              // Profile Icon
                              Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    LucideIcons.user,
                                    color: Colors.white,
                                    size: 29,
                                  ),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ProfileScreen(),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Floating Score Card
                    Positioned(
                      top: 130,
                      left: 24,
                      right: 24,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        LucideIcons.trophy,
                                        color: Colors.blue,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Your Eco Score",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                        Text(
                                          "$ecoScore",
                                          style: const TextStyle(
                                            color: Colors.blue,
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      level,
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      "Level",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade200,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "${50 - (ecoScore % 50)} points to next level!",
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 100),

                // 2️⃣ Explore Features Label
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    "Explore Features",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3️⃣ 3D GRID MENU (With Manual Image Controls)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.85, // Taller cards to fit images
                    children: [
                      // 🔵 Chatbot Card
                      _build3DGridCard(
                        title: "Eco-Chatbot",
                        subtitle: "Ask recycling\nquestions",
                        icon: LucideIcons.messageSquare,
                        color: Colors.blue.shade100,
                        imagePath: 'assets/images/bot.png',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChatbotScreen(),
                          ),
                        ),
                        // 🎛️ Manual Controls for Bot Image
                        imageHeight: 112,
                        imageRightOffset: -10, // Shift right slightly
                        imageBottomOffset: 0,
                      ),

                      // 🟢 Scan Card
                      _build3DGridCard(
                        title: "Waste Scan",
                        subtitle: "Identify waste\ntype",
                        icon: LucideIcons.camera,
                        color: Colors.green.shade100,
                        imagePath: 'assets/images/scan.png',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WasteScanScreen(),
                          ),
                        ),
                        // 🎛️ Manual Controls for Scan Image
                        imageHeight: 149,
                        imageFit: BoxFit.contain, // Ensure full scanner shows
                        imageBottomOffset: -25,
                        imageRightOffset: -15,
                      ),

                      // 🟣 Progress Card
                      _build3DGridCard(
                        title: "Eco-Progress",
                        subtitle: "Track your\njourney",
                        icon: LucideIcons.trendingUp,
                        color: Colors.purple.shade100,
                        imagePath: 'assets/images/progress.png',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EcoProgressScreen(),
                          ),
                        ),
                        // 🎛️ Manual Controls for Progress Image
                        imageHeight: 126,
                        imageRightOffset: -5,
                      ),

                      // 🟠 Profile Card
                      _build3DGridCard(
                        title: "Recent Activity",
                        subtitle: "View\nrecents",
                        icon: LucideIcons.history,
                        color: Colors.orange.shade100,
                        imagePath: 'assets/images/profile.png',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RecentActivityScreen(),
                          ),
                        ),
                        // 🎛️ Manual Controls for Profile Image
                        imageHeight: 123,
                        imageBottomOffset: 0,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  // ✨ Helper Widget with Manual Image Controls
  Widget _build3DGridCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String imagePath,
    required VoidCallback onTap,
    // 👇 Optional Parameters with Defaults
    double imageHeight = 110,
    BoxFit imageFit = BoxFit.cover,
    double imageRightOffset = 0,
    double imageBottomOffset = 0,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            // 1. Text & Icon Content (Top Left)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Small Icon Box
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 20, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  // Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Subtitle
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withOpacity(0.6),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),

            // 2. 3D Image (Bottom Right) with Manual Controls
            Positioned(
              bottom: imageBottomOffset,
              right: imageRightOffset,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(24),
                ),
                child: Image.asset(
                  imagePath,
                  height: imageHeight, // 🎛️ Size
                  fit: imageFit, // 🎛️ Fit
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

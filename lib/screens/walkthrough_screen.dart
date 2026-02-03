import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'auth_screen.dart';

class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends State<WalkthroughScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  Future<void> _completeWalkthrough() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenWalkthrough', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(bottom: 80),
        child: PageView(
          controller: _controller,
          onPageChanged: (index) => setState(() => isLastPage = index == 2),
          children: [
            _buildPage(
              color: Colors.green.shade100,
              icon: LucideIcons.scanLine,
              title: "Scan Waste",
              subtitle:
                  "Identify waste instantly using AI and get proper disposal instructions.",
            ),
            _buildPage(
              color: Colors.blue.shade100,
              icon: LucideIcons.messageCircle,
              title: "Ask EcoBot",
              subtitle:
                  "Get answers to all your recycling and environmental questions.",
            ),
            _buildPage(
              color: Colors.purple.shade100,
              icon: LucideIcons.trendingUp,
              title: "Track Impact",
              subtitle:
                  "Earn points, level up, and see how much CO2 you've saved!",
            ),
          ],
        ),
      ),
      bottomSheet: isLastPage
          ? Container(
              height: 80,
              width: double.infinity,
              color: Colors.green,
              child: TextButton(
                onPressed: _completeWalkthrough,
                child: const Text(
                  "Get Started",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              height: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _completeWalkthrough,
                    child: const Text("Skip"),
                  ),
                  Center(
                    child: SmoothPageIndicator(
                      controller: _controller,
                      count: 3,
                      effect: const WormEffect(activeDotColor: Colors.green),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _controller.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.ease,
                    ),
                    child: const Text("Next"),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPage({
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      color: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 150, color: Colors.black54),
          const SizedBox(height: 40),
          Text(
            title,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}

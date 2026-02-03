import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

// 📦 Custom Services & Widgets
import '../services/ml_service.dart';
import '../services/waste_data_service.dart'; // Ensure BinType Enum is here
import '../services/disposal_service.dart'; // Logic Brain
import '../widgets/eco_3d_bin_button.dart'; // 3D Buttons

class WasteScanScreen extends StatefulWidget {
  const WasteScanScreen({super.key});

  @override
  State<WasteScanScreen> createState() => _WasteScanScreenState();
}

class _WasteScanScreenState extends State<WasteScanScreen> {
  final MLService _mlService = MLService();
  File? _image;
  bool _scanning = false;
  Map<String, dynamic>? _result;

  // ✨ Track verification status to prevent double points
  bool _isDisposalVerified = false;

  @override
  void initState() {
    super.initState();
    _mlService.loadModel();
  }

  // 📸 Pick Image Logic (Now defaults strictly to Camera)
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // 🔒 STRICT MODE: Source is hardcoded to camera
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _scanning = true;
        _result = null;
        _isDisposalVerified = false; // Reset verification on new scan
      });
      _runClassification();
    }
  }

  // 🧠 Run AI Logic (With Safety Rule)
  Future<void> _runClassification() async {
    if (_image == null) return;

    // Simulate UX delay
    await Future.delayed(const Duration(seconds: 1));

    // 'result' might be null here
    final result = await _mlService.classifyImage(_image!);

    // ✅ FIX: Check if result is null before using it
    if (result == null) {
      setState(() {
        _scanning = false;
      });
      return;
    }

    // ----------------------------------------------------
    // 🛡️ APPLY PYTHON SAFETY LOGIC HERE
    // Logic: if predicted metal but low confidence (< 0.85), assume paper
    // ----------------------------------------------------
    String label = result['label'];
    double confidence = result['confidence'] ?? 0.0;

    if (label == "metal" && confidence < 0.85) {
      debugPrint("🛡️ Safety Rule Triggered: Metal ($confidence) -> Paper");
      label = "paper";
      // Update the result map to reflect the safety change
      result['label'] = "paper";
    }
    // ----------------------------------------------------

    setState(() {
      _result = result;
      _scanning = false;
    });
  }

  // ⚙️ HANDLER: User Clicks a Bin Button
  void _handleBinClick(BinType selectedBin) {
    if (_result == null || _isDisposalVerified) return;

    String label = _result!['label'];

    // Special Logic for Organic:
    // If label is organic, we assume Wet if they clicked Green, Dry if they clicked Blue.
    bool? isWetOrganic;
    if (label == 'organic') {
      isWetOrganic = (selectedBin == BinType.green);
    }

    // 1. Validate Logic (Using DisposalService)
    DisposalResult validation = DisposalService.validateDisposal(
      mlLabel: label,
      userSelectedBin: selectedBin,
      isWetOrganic: isWetOrganic,
    );

    // 2. Show Feedback (SnackBar)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(validation.feedbackMessage),
        backgroundColor: validation.isCorrect ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    // 3. If Correct -> Update Score & Lock Interface
    if (validation.isCorrect) {
      setState(() {
        _isDisposalVerified = true; // Lock buttons, show Success Badge
      });
      _updateEcoScoreInFirebase(label, validation.scoreAwarded);
    }
  }

  // 🔥 Firebase Update Logic
  Future<void> _updateEcoScoreInFirebase(String label, int points) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    var wasteInfo = WasteDataService.getWasteDetails(label);
    double co2Saved = wasteInfo['co2Saved'] ?? 0.0;

    // Create the formatted string for History
    String detailedResult =
        """
🗑️ Waste Type: ${wasteInfo['name']}
♻️ Recyclable: Yes
✅ Disposal: Verified Correct
🌱 CO₂ Saved: $co2Saved kg
""";

    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    // 1. Add to History
    await userRef.collection('scanHistory').add({
      'wasteType': wasteInfo['name'],
      'timestamp': FieldValue.serverTimestamp(),
      'points': points,
      'co2Saved': co2Saved,
      'details': detailedResult,
    });

    // 2. Atomic Increment Score
    await userRef.update({
      'ecoScore': FieldValue.increment(points),
      'totalScans': FieldValue.increment(1),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4), // Light Green bg
      appBar: AppBar(
        title: const Text(
          "Waste Scanner",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Image Display Area
                  Center(
                    child: _image == null
                        ? _buildPlaceholder()
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(
                              _image!,
                              height: 300,
                              width: 300,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),

                  const SizedBox(height: 20),

                  // State Handling
                  if (_scanning)
                    const Column(
                      children: [
                        CircularProgressIndicator(color: Colors.green),
                        SizedBox(height: 10),
                        Text(
                          "AI Analyzing...",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  else if (_result != null)
                    _buildResultCard(_result!),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Bottom Buttons (Hide if result is shown to focus on bins)
          if (!_scanning && _result == null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // 👇 ONLY CAMERA BUTTON NOW
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _pickImage, // Calls updated function
                      icon: const Icon(LucideIcons.camera, color: Colors.white),
                      label: const Text(
                        "Take Photo",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ),

                  // Gallery button removed here ❌
                  const SizedBox(height: 12),
                  const Text(
                    "Snap a real-time photo to verify impact!",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.green.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.scanLine,
            size: 60,
            color: Colors.green.withOpacity(0.8),
          ),
          const SizedBox(height: 10),
          Text(
            "Tap 'Take Photo'",
            style: TextStyle(
              color: Colors.green.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result) {
    String label = result['label'];

    // 🟠 CASE: UNCERTAIN / NOT WASTE (Error State)
    if (label == 'not_waste' || label == 'uncertain') {
      bool isUncertain = label == 'uncertain';
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isUncertain ? Colors.orange.shade50 : Colors.red.shade50,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isUncertain ? Colors.orange.shade200 : Colors.red.shade200,
          ),
        ),
        child: Column(
          children: [
            Icon(
              isUncertain ? LucideIcons.alertTriangle : LucideIcons.xCircle,
              color: isUncertain ? Colors.orange : Colors.red,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              isUncertain ? "Uncertain Object" : "Not a Waste",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isUncertain ? Colors.orange : Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "We couldn't identify this clearly. Please try again.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ],
        ),
      );
    }

    // 🟢 CASE: VALID WASTE
    var data = WasteDataService.getWasteDetails(label);
    double co2Saved = data['co2Saved'] ?? 0.0;
    double extraCo2 = co2Saved * 1.5;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.check,
                  color: Colors.green,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Identified: ${data['name']}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 30, thickness: 1),

          // Details Rows
          _buildInfoRow("🗑️ Waste Type", data['name']),
          _buildInfoRow("♻️ Recyclable", "Yes"),

          // ⏳ Dynamic Decomposition Text
          _buildInfoRow(
            "⏳ Decomposition",
            label == 'paper'
                ? "2-6 weeks"
                : (label.contains('mobile') ? "1000+ years" : "~450 years"),
          ),

          // 🌍 Dynamic Impact Text
          _buildInfoRow("🌍 Impact", label == 'paper' ? "Low" : "High"),

          const SizedBox(height: 20),

          // Instructions
          const Text(
            "♻️ Instructions:",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...List.generate(
            data['instructions'].length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                "• ${data['instructions'][index]}",
                style: const TextStyle(color: Colors.black87),
              ),
            ),
          ),

          const SizedBox(height: 25),

          // 👇 BIN SELECTION LOGIC (Inside the Card)
          if (!_isDisposalVerified) ...[
            // 🟡 Prompt User
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: const Row(
                children: [
                  Icon(LucideIcons.helpCircle, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Select correct bin to earn points!",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 🗑️ 3D Bins Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Eco3DBinButton(
                  imageUrl:
                      'https://cdn-icons-png.flaticon.com/512/3502/3502601.png', // Wet
                  label: "Wet",
                  color: Colors.green,
                  onTap: () => _handleBinClick(BinType.green),
                ),
                Eco3DBinButton(
                  imageUrl:
                      'https://cdn-icons-png.flaticon.com/512/3502/3502652.png', // Dry
                  label: "Dry",
                  color: Colors.blue,
                  onTap: () => _handleBinClick(BinType.blue),
                ),
                Eco3DBinButton(
                  imageUrl:
                      'https://cdn-icons-png.flaticon.com/512/484/484662.png', // E-Waste
                  label: "E-Waste",
                  color: Colors.red,
                  onTap: () => _handleBinClick(BinType.red),
                ),
              ],
            ),
          ] else ...[
            // ✅ Success Verification Badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green),
              ),
              child: Column(
                children: [
                  const Icon(LucideIcons.award, color: Colors.green, size: 40),
                  const SizedBox(height: 8),
                  const Text(
                    "Disposal Verified!",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    "You earned points for helping the planet!",
                    style: TextStyle(color: Colors.green.shade700),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // Stats
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.leaf, size: 20, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            color: Colors.black87,
                            fontFamily: 'Inter',
                          ),
                          children: [
                            const TextSpan(text: "CO₂ Saved: "),
                            TextSpan(
                              text: "$co2Saved kg",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      LucideIcons.flame,
                      size: 20,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            color: Colors.black87,
                            fontFamily: 'Inter',
                          ),
                          children: [
                            const TextSpan(text: "Emitted if NOT recycled: "),
                            TextSpan(
                              text: "${extraCo2.toStringAsFixed(1)} kg",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

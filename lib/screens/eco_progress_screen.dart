import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_icons/lucide_icons.dart';

class EcoProgressScreen extends StatefulWidget {
  const EcoProgressScreen({super.key});

  @override
  State<EcoProgressScreen> createState() => _EcoProgressScreenState();
}

class _EcoProgressScreenState extends State<EcoProgressScreen> {
  final user = FirebaseAuth.instance.currentUser;
  bool _isLoading = true;

  // 📈 Graph Data
  Map<int, double> _weeklyPoints = {};
  double _maxPoints = 100;
  int _totalScore = 0;

  // 📊 Stats Data
  Map<String, double> _wasteTypeMap = {}; // {"Plastic": 5, "Metal": 2}
  double _totalCo2 = 0;
  int _totalScans = 0;
  String _topWasteType = "None";

  @override
  void initState() {
    super.initState();
    _fetchProgressData();
  }

  Future<void> _fetchProgressData() async {
    if (user == null) return;

    try {
      // 1. User Doc (Total Score)
      var userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();
      if (userDoc.exists) {
        setState(() {
          _totalScore = userDoc.data()?['ecoScore'] ?? 0;
        });
      }

      // 2. Scan History (All time for stats, Last 7 days for Graph)
      var allHistory = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('scanHistory')
          .orderBy('timestamp', descending: true)
          .get();

      DateTime now = DateTime.now();
      DateTime sevenDaysAgo = now.subtract(const Duration(days: 7));

      Map<int, double> tempGraph = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0};
      Map<String, double> tempWasteMap = {};
      double tempCo2 = 0;
      double maxP = 0;

      for (var doc in allHistory.docs) {
        var data = doc.data();
        Timestamp ts = data['timestamp'];
        double points = (data['points'] ?? 0).toDouble();
        double co2 = (data['co2Saved'] ?? 0.0).toDouble();
        String type = data['wasteType'] ?? 'Unknown';

        // 🟢 Calculate Overall Stats
        tempCo2 += co2;
        tempWasteMap[type] = (tempWasteMap[type] ?? 0) + 1;

        // 🟢 Calculate Weekly Graph Data (Only if within 7 days)
        if (ts.toDate().isAfter(sevenDaysAgo)) {
          int weekday = ts.toDate().weekday;
          tempGraph[weekday] = (tempGraph[weekday] ?? 0) + points;
        }
      }

      // Find Max for Graph Scaling
      tempGraph.forEach((key, value) {
        if (value > maxP) maxP = value;
      });

      // Find Top Waste Type
      String topType = "None";
      double topCount = 0;
      tempWasteMap.forEach((key, value) {
        if (value > topCount) {
          topCount = value;
          topType = key;
        }
      });

      setState(() {
        _weeklyPoints = tempGraph;
        _maxPoints = maxP == 0 ? 50 : maxP * 1.2;
        _wasteTypeMap = tempWasteMap;
        _totalCo2 = tempCo2;
        _totalScans = allHistory.docs.length;
        _topWasteType = topType;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching data: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          "Your Impact 🌍",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🏆 Score Summary Card
                  _buildSummaryCard(),

                  const SizedBox(height: 24),

                  // 📊 1. Waste Breakdown (Pie Chart)
                  const Text(
                    "Waste Breakdown",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildPieChartSection(),

                  const SizedBox(height: 24),

                  // 📈 2. Weekly Graph
                  const Text(
                    "Weekly Points Trend",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildGraphSection(),

                  const SizedBox(height: 24),

                  // 🌍 3. Detailed Stats Grid
                  const Text(
                    "Lifetime Stats",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildStatsGrid(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  // 🏆 Top Card
  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade800, Colors.green.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Total Eco Score",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                "$_totalScore",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Level: ${_totalScore > 500 ? 'Expert' : 'Eco Warrior'}",
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.medal, color: Colors.white, size: 40),
          ),
        ],
      ),
    );
  }

  // 📊 Pie Chart Widget
  // 📊 Pie Chart Widget (Fixed Overflow)
  Widget _buildPieChartSection() {
    if (_wasteTypeMap.isEmpty) {
      return const Center(
        child: Text(
          "No data yet. Start recycling!",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Determine colors for keys
    Color getColor(String type) {
      String t = type.toLowerCase();
      if (t.contains("plastic")) return Colors.blue;
      if (t.contains("organic") || t.contains("wet")) return Colors.green;
      if (t.contains("metal")) return Colors.grey;
      if (t.contains("glass")) return Colors.amber;
      if (t.contains("mobile")) return Colors.indigoAccent;
      if (t.contains("e-waste") || t.contains("electronic")) return Colors.red;
      return Colors.purple;
    }

    return Container(
      height: 220, // Fixed height container
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // The Chart (Left Side)
          Expanded(
            flex: 1,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 30,
                sections: _wasteTypeMap.entries.map((e) {
                  return PieChartSectionData(
                    color: getColor(e.key),
                    value: e.value,
                    // Simple percentage logic
                    title: '${((e.value / _totalScans) * 100).toInt()}%',
                    radius: 40,
                    titleStyle: const TextStyle(
                      fontSize: 10, // Font chhota kiya taaki overlap na ho
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(width: 16), // Gap between chart and legend
          // The Legend (Right Side) - SCROLLABLE FIX 🛠️
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              // ✨ Added Scroll View here
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _wasteTypeMap.keys.map((key) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: getColor(key),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          // ✨ Prevents text from going off-screen horizontally
                          child: Text(
                            key,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 📈 Stock Market Graph Widget
  // 📈 Premium Stock Market Graph Widget
  Widget _buildGraphSection() {
    return Container(
      height: 300,
      padding: const EdgeInsets.fromLTRB(10, 24, 24, 10), // Padding adjusted
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 10, bottom: 20),
            child: Text(
              "Activity Trends",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
          ),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _maxPoints / 4, // 4 Grid lines
                  getDrawingHorizontalLine: (value) {
                    return FlLine(color: Colors.grey.shade100, strokeWidth: 1);
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  // Left Titles (Y-Axis Numbers)
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      interval: _maxPoints / 4,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox.shrink();
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),

                  // Bottom Titles (Days)
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        const style = TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        );
                        String text;
                        switch (value.toInt()) {
                          case 1:
                            text = 'Mon';
                            break;
                          case 2:
                            text = 'Tue';
                            break;
                          case 3:
                            text = 'Wed';
                            break;
                          case 4:
                            text = 'Thu';
                            break;
                          case 5:
                            text = 'Fri';
                            break;
                          case 6:
                            text = 'Sat';
                            break;
                          case 7:
                            text = 'Sun';
                            break;
                          default:
                            text = '';
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(text, style: style),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 1,
                maxX: 7,
                minY: 0,
                maxY: _maxPoints, // Dynamic Max
                lineBarsData: [
                  LineChartBarData(
                    spots: _weeklyPoints.entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                    isCurved: true,
                    curveSmoothness: 0.35, // ✨ Thoda smooth curve
                    preventCurveOverShooting:
                        true, // ✨ IMP: Ye curve ko neeche girne se rokega
                    color: Colors.green,
                    barWidth: 3,
                    isStrokeCapRound: true,

                    // ✨ Show Dots (Nodes) for better visibility
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: Colors.white,
                          strokeWidth: 2,
                          strokeColor: Colors.green,
                        );
                      },
                    ),

                    // ✨ Gradient Fill Area
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          Colors.green.withOpacity(0.3),
                          Colors.green.withOpacity(0.05),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🌍 Stats Grid
  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _statCard("Scans", "$_totalScans", LucideIcons.scanLine, Colors.blue),
        _statCard(
          "CO₂ Saved",
          "${_totalCo2.toStringAsFixed(1)} kg",
          LucideIcons.leaf,
          Colors.green,
        ),
        _statCard(
          "Top Waste",
          _topWasteType,
          LucideIcons.recycle,
          Colors.orange,
        ),
        _statCard(
          "Streak",
          "3 Days",
          LucideIcons.flame,
          Colors.red,
        ), // Placeholder for now
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const Spacer(),
              // Mini graph decoration (static)
              Container(
                width: 30,
                height: 4,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

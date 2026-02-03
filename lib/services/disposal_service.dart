import 'waste_data_service.dart';

class DisposalResult {
  final bool isCorrect;
  final int scoreAwarded;
  final String feedbackMessage;

  DisposalResult({
    required this.isCorrect,
    required this.scoreAwarded,
    required this.feedbackMessage,
  });
}

class DisposalService {
  static DisposalResult validateDisposal({
    required String mlLabel,
    required BinType userSelectedBin,
    bool? isWetOrganic, // Only for Organic items
  }) {
    // 1. Get Data
    var wasteDetails = WasteDataService.getWasteDetails(mlLabel);
    BinType? correctBin = wasteDetails['correctBin'];
    double co2 = wasteDetails['co2Saved'] ?? 0.0;

    // Calculate Score (CO2 * 10)
    int potentialScore = (co2 * 10).ceil();

    // 2. LOGIC: Handle Organic Special Case
    if (mlLabel.toLowerCase() == 'organic') {
      // Agar user ne kaha Wet hai -> Green Bin hona chahiye
      if (isWetOrganic == true) {
        correctBin = BinType.green;
      }
      // Agar user ne kaha Dry hai -> Blue Bin hona chahiye
      else {
        correctBin = BinType.blue;
      }
    }

    // 3. COMPARE: User Selection vs Correct Answer
    bool isSuccess = (userSelectedBin == correctBin);

    // 4. Return Result
    if (isSuccess) {
      return DisposalResult(
        isCorrect: true,
        scoreAwarded: potentialScore,
        feedbackMessage: "Correct! +$potentialScore Eco Points 🌿",
      );
    } else {
      String correctName = _getBinName(correctBin!);
      return DisposalResult(
        isCorrect: false,
        scoreAwarded: 0,
        feedbackMessage: "Oops! Incorrect. Try the $correctName.",
      );
    }
  }

  static String _getBinName(BinType bin) {
    switch (bin) {
      case BinType.green:
        return "Green Bin (Wet)";
      case BinType.blue:
        return "Blue Bin (Dry)";
      case BinType.red:
        return "Red Bin (E-Waste)";
    }
  }
}

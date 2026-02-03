// // 🟢 1. Define BinType Enum (Ye zaroori hai error hatane ke liye)
// enum BinType { green, blue, red }

// class WasteDataService {
//   static Map<String, dynamic> getWasteDetails(String label) {
//     String key = label.trim().toLowerCase();

//     switch (key) {
//       // 🟢 PLASTIC -> DRY BIN (BLUE)
//       case 'plastic':
//         return {
//           'name': 'Plastic',
//           'correctBin': BinType.blue, // 👈 New: Logic ke liye
//           'co2Saved': 1.2,
//           'instructions': [
//             'Rinse container to remove food.',
//             'Check recycling symbol (PET, HDPE).',
//             'Crush bottle to save space.',
//             'Do not mix with organic waste.',
//           ],
//         };

//       // ⚪ METAL -> DRY BIN (BLUE)
//       case 'metal':
//         return {
//           'name': 'Metal',
//           'correctBin': BinType.blue,
//           'co2Saved': 2.5,
//           'instructions': [
//             'Rinse cans thoroughly.',
//             'Remove paper labels if possible.',
//             'Place in metal recycling bin.',
//             'Handle sharp edges carefully.',
//           ],
//         };

//       // 🟡 GLASS (Clean) -> DRY BIN (BLUE)
//       case 'clean_glass':
//         return {
//           'name': 'Clean Glass',
//           'correctBin': BinType.blue,
//           'co2Saved': 0.8,
//           'instructions': [
//             'Rinse thoroughly.',
//             'Remove lids/corks.',
//             'Do not break glass.',
//             'Place in glass bin.',
//           ],
//         };

//       // 🟢 GLASS (Coloured) -> DRY BIN (BLUE)
//       case 'coloured_glass':
//         return {
//           'name': 'Coloured Glass',
//           'correctBin': BinType.blue,
//           'co2Saved': 0.8,
//           'instructions': [
//             'Rinse thoroughly.',
//             'Separate by color if required.',
//             'Remove caps.',
//             'Avoid ceramics.',
//           ],
//         };

//       // 🔋 BATTERIES -> RED BIN (E-Waste)
//       case 'e_waste_battries':
//         return {
//           'name': 'Batteries (E-Waste)',
//           'correctBin': BinType.red, // 👈 Red Bin logic
//           'co2Saved': 4.5,
//           'instructions': [
//             'Never throw in trash (Fire Risk!).',
//             'Tape battery ends.',
//             'Store in cool, dry place.',
//             'Take to battery drop-off point.',
//           ],
//         };

//       // 💻 LAPTOP -> RED BIN (E-Waste)
//       case 'e_waste_laptop':
//         return {
//           'name': 'Laptop (E-Waste)',
//           'correctBin': BinType.red,
//           'co2Saved': 15.0,
//           'instructions': [
//             'Wipe personal data (Factory Reset).',
//             'Do not throw in household bins.',
//             'Donate if working.',
//             'Take to certified e-waste recycler.',
//           ],
//         };

//       // 📱 MOBILE -> RED BIN (E-Waste)
//       case 'e_waste_mobile':
//         return {
//           'name': 'Mobile Phone (E-Waste)',
//           'correctBin': BinType.red,
//           'co2Saved': 10.0,
//           'instructions': [
//             'Factory reset and wipe data.',
//             'Remove SIM and Memory cards.',
//             'Remove battery if possible.',
//             'Drop at e-waste collection center.',
//           ],
//         };

//       // 🍎 ORGANIC -> SPECIAL CASE (Null here, logic handles Wet/Dry later)
//       case 'organic':
//         return {
//           'name': 'Organic Waste',
//           'correctBin': null, // Logic service decide karega (Wet/Dry)
//           'co2Saved': 0.5,
//           'instructions': [
//             'Use for composting.',
//             'Separate from plastic.',
//             'Keep covered.',
//             'Dispose in green bin.',
//           ],
//         };

//       // ❌ UNKNOWN
//       case 'not_waste':
//       default:
//         return {
//           'name': 'Unknown / Not Waste',
//           'correctBin': null,
//           'co2Saved': 0.0,
//           'instructions': [
//             'Item not recognized as recyclable.',
//             'Please scan a valid waste item.',
//           ],
//         };
//     }
//   }
// }
import 'package:flutter/material.dart';

// 🟢 1. Define BinType Enum
enum BinType { green, blue, red }

class WasteDataService {
  static Map<String, dynamic> getWasteDetails(String label) {
    String key = label.trim().toLowerCase();

    // 🟢 Match Logic with Python Script
    switch (key) {
      // 📄 PAPER (New Class) -> BLUE BIN
      case 'paper':
        return {
          'name': 'Paper',
          'correctBin': BinType.blue,
          'co2Saved': 0.6, // Matches Python
          'instructions': [
            'Ensure paper is clean and dry.',
            'Remove staples, clips, or plastic.',
            'Do not recycle wet or oily paper.',
            'Place in paper recycling bin.',
          ],
        };

      // 🔵 PLASTIC -> BLUE BIN
      case 'plastic':
        return {
          'name': 'Plastic',
          'correctBin': BinType.blue,
          'co2Saved': 1.2,
          'instructions': [
            'Rinse the plastic item.',
            'Remove caps or labels.',
            'Compress if possible.',
            'Send for recycling.',
          ],
        };

      // ⚪ METAL -> BLUE BIN
      case 'metal':
        return {
          'name': 'Metal',
          'correctBin': BinType.blue,
          'co2Saved': 2.5,
          'instructions': [
            'Clean food residue.',
            'Flatten cans.',
            'Separate different metals.',
            'Recycle through metal collection.',
          ],
        };

      // 🟡 CLEAN GLASS -> BLUE BIN
      case 'clean_glass':
        return {
          'name': 'Clean Glass',
          'correctBin': BinType.blue,
          'co2Saved': 0.3,
          'instructions': [
            'Rinse thoroughly.',
            'Remove lids.',
            'Avoid breaking.',
            'Recycle safely.',
          ],
        };

      // 🟢 COLOURED GLASS -> BLUE BIN
      case 'coloured_glass':
        return {
          'name': 'Coloured Glass',
          'correctBin': BinType.blue,
          'co2Saved': 0.25,
          'instructions': [
            'Clean glass.',
            'Remove caps.',
            'Recycle separately.',
          ],
        };

      // 🔋 BATTERIES -> RED BIN
      case 'e_waste_battries':
        return {
          'name': 'Batteries (E-Waste)',
          'correctBin': BinType.red,
          'co2Saved': 3.0,
          'instructions': [
            'Do not crush battery.',
            'Tape terminals.',
            'Drop at battery collection point.',
          ],
        };

      // 💻 LAPTOP -> RED BIN
      case 'e_waste_laptop':
        return {
          'name': 'Laptop (E-Waste)',
          'correctBin': BinType.red,
          'co2Saved': 8.0,
          'instructions': [
            'Backup data.',
            'Remove battery if possible.',
            'Submit to certified recycler.',
          ],
        };

      // 📱 MOBILE -> RED BIN
      case 'e_waste_mobile':
        return {
          'name': 'Mobile Phone (E-Waste)',
          'correctBin': BinType.red,
          'co2Saved': 5.0,
          'instructions': [
            'Backup and wipe data.',
            'Remove SIM & memory card.',
            'Do not throw in trash.',
            'Submit to e-waste center.',
          ],
        };

      // 🍎 ORGANIC -> GREEN BIN (Logic handled in UI for Wet/Dry)
      case 'organic':
        return {
          'name': 'Organic Waste',
          'correctBin': null, // Logic service handles Wet/Dry
          'co2Saved': 0.8,
          'instructions': [
            'Separate organic waste.',
            'Use for composting.',
            'Keep covered.',
          ],
        };

      // ❌ UNKNOWN
      case 'not_waste':
      default:
        return {
          'name': 'Unknown / Not Waste',
          'correctBin': null,
          'co2Saved': 0.0,
          'instructions': [
            'Item not recognized as recyclable.',
            'Please scan a valid waste item.',
          ],
        };
    }
  }
}

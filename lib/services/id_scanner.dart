// import 'dart:io';

// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';


// class IdScanner {

//   final TextRecognizer _textRecognizer =
//       TextRecognizer();

//   Future<Map<String, dynamic>> scan(
//     String imagePath,
//   ) async {

//     final inputImage =
//         InputImage.fromFile(
//       File(imagePath),
//     );

//     final RecognizedText recognizedText =
//         await _textRecognizer.processImage(
//       inputImage,
//     );

//     final rawText =
//         recognizedText.text;

//     print("=========== OCR TEXT ===========");
//     print(rawText);

//     final lines = rawText
//         .split('\n')
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();

//     // =================================================
//     // VARIABLES
//     // =================================================

//     String studentName = 'Unknown';
//     String studentId = 'Unknown';
//     String department = 'Unknown';
//     String degree = 'Unknown';

//     // =================================================
//     // FIND STUDENT ID
//     // =================================================

//     for (final line in lines) {

//       final clean =
//           line.replaceAll(' ', '');

//       // Examples:
//       // BSE-23F-093
//       // BCS-22M-001
//       // BBA-21E-100

//       if (RegExp(
//         r'^[A-Z]{2,5}-\d{2}[A-Z]-\d+$',
//       ).hasMatch(clean)) {

//         studentId = clean;

//         final index =
//             lines.indexOf(line);

//         // =========================================
//         // NAME IS USUALLY ABOVE ID
//         // =========================================

//         if (index > 0) {

//           final possibleName =
//               lines[index - 1];

//           if (!_isInvalidName(
//               possibleName)) {

//             studentName =
//                 possibleName;
//           }
//         }

//         break;
//       }
//     }

//     // =================================================
//     // FIND DEPARTMENT
//     // =================================================

//     for (final line in lines) {

//       final lower =
//           line.toLowerCase();

//       // Example:
//       // Department of Software Engineering

//       if (lower.contains(
//           'department of')) {

//         department = line;
//         break;
//       }
//     }

//     // =================================================
//     // FIND DEGREE
//     // =================================================

//     for (final line in lines) {

//       final upper =
//           line.toUpperCase();

//       // Example:
//       // BS Software Engineering
//       // BBA Morning
//       // MBA Evening

//       if (upper.startsWith('BS ') ||
//           upper.startsWith('BBA') ||
//           upper.startsWith('MBA') ||
//           upper.startsWith('BE ') ||
//           upper.startsWith('MS ')) {

//         degree = line;
//         break;
//       }
//     }

//     // =================================================
//     // RETURN DATA
//     // =================================================

//     return {

//       'name': studentName,

//       'id': studentId,

//       'department': department,

//       'degree': degree,

//       'fullText': rawText,
//     };
//   }

//   // ===================================================
//   // INVALID NAME CHECK
//   // ===================================================

//   bool _isInvalidName(
//     String text,
//   ) {

//     final lower =
//         text.toLowerCase();

//     return lower.contains('university') ||
//         lower.contains('department') ||
//         lower.contains('student') ||
//         lower.contains('card') ||
//         lower.contains('fall') ||
//         lower.contains('spring');
//   }

//   // ===================================================
//   // DISPOSE
//   // ===================================================

//   void dispose() {
//     _textRecognizer.close();
//   }
// }
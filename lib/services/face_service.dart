// // import 'dart:io';
// // import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

// // class FaceService {
// //   final FaceDetector detector = FaceDetector(
// //     options: FaceDetectorOptions(
// //       enableContours: true,
// //       enableLandmarks: true,
// //       performanceMode: FaceDetectorMode.accurate,
// //     ),
// //   );

// //   Future<bool> hasFace(String imagePath) async {
// //     final inputImage = InputImage.fromFile(File(imagePath));

// //     final faces = await detector.processImage(inputImage);

// //     return faces.isNotEmpty;
// //   }
// // }
// import 'dart:io';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

// class FaceService {

//   final FaceDetector detector =
//       FaceDetector(
//     options: FaceDetectorOptions(
//       enableContours: true,
//       enableClassification: true,
//     ),
//   );

//   Future<bool> hasFace(
//     String imagePath,
//   ) async {

//     final inputImage =
//         InputImage.fromFile(
//       File(imagePath),
//     );

//     final faces =
//         await detector.processImage(
//       inputImage,
//     );

//     return faces.isNotEmpty;
//   }

//   void dispose() {
//     detector.close();
//   }
// }
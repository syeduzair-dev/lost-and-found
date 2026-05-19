// import 'dart:io';
// import 'package:image/image.dart' as img;

// class CardCropService {
//   Future<String> autoCrop(String path) async {
//     final bytes = await File(path).readAsBytes();

//     final image = img.decodeImage(bytes);

//     if (image == null) {
//       return path;
//     }

//     // SIMPLE AUTO CROP
//     final cropped = img.copyCrop(
//       image,
//       x: 40,
//       y: 100,
//       width: image.width - 80,
//       height: image.height - 200,
//     );

//     final newPath = path.replaceAll('.jpg', '_crop.jpg');

//     await File(newPath).writeAsBytes(
//       img.encodeJpg(cropped),
//     );

//     return newPath;
//   }
// }
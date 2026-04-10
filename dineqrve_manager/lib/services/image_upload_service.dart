import 'dart:convert';
import 'dart:html' as html; // For web only
import 'package:http/http.dart' as http;
import 'dart:async';

class ImageUploadService {
  static const String baseUrl =
      'https://web-production-4c9c0.up.railway.app/api';

  // Pick image from gallery (works on web)
  static Future<html.File?> pickImageFromGallery() async {
    final completer = Completer<html.File?>();

    final input = html.FileUploadInputElement()
      ..accept = 'image/*'
      ..multiple = false;
    input.click();

    input.onChange.listen((e) {
      final files = input.files;
      if (files!.isNotEmpty) {
        completer.complete(files[0]);
      } else {
        completer.complete(null);
      }
    });

    return completer.future;
  }

  // For camera on web - just use gallery since web cameras are limited
  static Future<html.File?> pickImageFromCamera() async {
    // For web, camera support is limited, so we'll use gallery
    return pickImageFromGallery();
  }

  // Upload image to server (web compatible)
  static Future<String?> uploadImage(html.File imageFile, {int? itemId}) async {
    try {
      final reader = html.FileReader();
      final completer = Completer<String?>();

      reader.onLoadEnd.listen((e) async {
        final base64 = reader.result as String;
        // Remove the data:image/jpeg;base64, prefix
        final base64Data = base64.split(',').last;

        try {
          final response = await http.post(
            Uri.parse('$baseUrl/upload/image-web'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'image': base64Data,
              'filename': imageFile.name,
              'item_id': itemId,
            }),
          );

          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            completer.complete(data['image_url']);
          } else {
            print('Upload failed: ${response.body}');
            completer.complete(null);
          }
        } catch (e) {
          print('Error uploading: $e');
          completer.complete(null);
        }
      });

      reader.readAsDataUrl(imageFile);
      return completer.future;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
}

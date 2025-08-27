import 'dart:io';
import 'package:dio/dio.dart';

class CloudinaryService {
  final String cloudName =
      "dpumyrdxm"; // Replace with actual Cloudinary cloud name
  final String uploadPreset = "ShareBite"; // Your Cloudinary upload preset

  Future<String?> uploadImage(File image) async {
    try {
      String fileName =
          image.path.split('/').last.replaceAll("/", "_"); // Fix slashes issue

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(image.path, filename: fileName),
        "upload_preset": uploadPreset, // Include upload preset
      });

      Response response = await Dio().post(
        "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
        data: formData,
      );

      if (response.statusCode == 200) {
        return response.data["secure_url"]; // Return the uploaded image URL
      } else {
        print("Cloudinary Upload Failed: ${response.data}");
        return null;
      }
    } catch (e) {
      print("Cloudinary Upload Exception: $e");
      return null;
    }
  }
}

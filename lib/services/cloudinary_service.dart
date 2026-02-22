import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'cloudinary_config.dart';

class CloudinaryService {
  Future<String?> uploadImage(dynamic imageFile) async {
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload');
      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = CloudinaryConfig.uploadPreset;
      request.fields['folder'] = 'vehicles';
      
      if (imageFile is File) {
        request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
      } else if (imageFile is List<int>) {
        request.files.add(http.MultipartFile.fromBytes('file', imageFile, filename: 'photo.jpg'));
      }
      
      final response = await request.send();
      final body = await response.stream.bytesToString();
      final json = jsonDecode(body);
      
      if (response.statusCode == 200) {
        return json['secure_url'] as String;
      }
      return null;
    } catch (e) {
      print('Cloudinary error: $e');
      return null;
    }
  }

  Future<List<String>> uploadImages(List<dynamic> files) async {
    final urls = <String>[];
    for (final f in files) {
      final url = await uploadImage(f);
      if (url != null) urls.add(url);
    }
    return urls;
  }
}

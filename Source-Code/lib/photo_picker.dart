import 'dart:convert';
import 'package:image_picker/image_picker.dart';

/// Picks a photo from the device gallery and returns a compact base64 data URI
/// that can be persisted offline in the local database.
Future<String?> pickPhotoData({ImageSource source = ImageSource.gallery}) async {
  try {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 900,
      maxHeight: 900,
      imageQuality: 70,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final mime = file.mimeType ?? 'image/jpeg';
    return 'data:$mime;base64,${base64Encode(bytes)}';
  } catch (_) {
    return null;
  }
}

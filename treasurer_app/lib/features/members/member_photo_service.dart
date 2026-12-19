import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Captures a member photo and stores a small local copy for offline sync.
class MemberPhotoService {
  final ImagePicker _picker = ImagePicker();

  /// Returns the local path of a ~400px JPEG (typically 30–50 KB), or null
  /// when the user cancels or the image cannot be processed.
  Future<String?> pickAndStore({
    required String memberId,
    required ImageSource source,
  }) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (picked == null) return null;

    final bytes = await FlutterImageCompress.compressWithFile(
      picked.path,
      minWidth: 400,
      minHeight: 400,
      quality: 70,
      autoCorrectionAngle: true,
      format: CompressFormat.jpeg,
    );
    if (bytes == null) return null;

    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory(
      '${documents.path}${Platform.pathSeparator}member_photos',
    );
    await folder.create(recursive: true);
    final target = File('${folder.path}${Platform.pathSeparator}$memberId.jpg');
    await target.writeAsBytes(bytes);
    return target.path;
  }
}

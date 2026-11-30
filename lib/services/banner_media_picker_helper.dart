import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class PickedBannerMedia {
  final String name;
  final String mediaType; // 'photo' or 'video'
  final Uint8List bytes;
  final String? path;

  const PickedBannerMedia({
    required this.name,
    required this.mediaType,
    required this.bytes,
    this.path,
  });
}

Future<PickedBannerMedia?> pickBannerMedia({required bool isVideo}) async {
  final picker = ImagePicker();
  final XFile? file = isVideo
      ? await picker.pickVideo(source: ImageSource.gallery)
      : await picker.pickImage(source: ImageSource.gallery);
  if (file == null) return null;

  final bytes = await file.readAsBytes();
  return PickedBannerMedia(
    name: file.name,
    mediaType: isVideo ? 'video' : 'photo',
    bytes: bytes,
    path: file.path,
  );
}

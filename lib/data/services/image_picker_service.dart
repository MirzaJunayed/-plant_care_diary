import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

// SERVICE INTERFACE
abstract class ImagePickerService {
  Future<Uint8List?> takePhoto();

  Future<Uint8List?> chooseFromGallery();
}

// REAL DEVICE IMPLEMENTATION
class RealImagePickerService implements ImagePickerService {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<Uint8List?> takePhoto() async {
    return _pickImage(ImageSource.camera);
  }

  @override
  Future<Uint8List?> chooseFromGallery() async {
    return _pickImage(ImageSource.gallery);
  }

  Future<Uint8List?> _pickImage(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image == null) {
      return null;
    }

    return await image.readAsBytes();
  }
}

// FAKE IMPLEMENTATION FOR TESTING
class FakeImagePickerService implements ImagePickerService {
  final Uint8List? imageBytes;
  final bool permissionDenied;

  FakeImagePickerService({
    this.imageBytes,
    this.permissionDenied = false,
  });

  @override
  Future<Uint8List?> takePhoto() async {
    return _getImage();
  }

  @override
  Future<Uint8List?> chooseFromGallery() async {
    return _getImage();
  }

  Future<Uint8List?> _getImage() async {
    if (permissionDenied) {
      throw Exception('Photo permission denied.');
    }

    return imageBytes;
  }
}
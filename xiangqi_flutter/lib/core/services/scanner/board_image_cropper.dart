import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class BoardImageCropper {
  final ImagePicker _picker = ImagePicker();

  /// Chọn ảnh từ Camera hoặc Thư viện, sau đó mở khung cắt 4 cạnh bàn cờ.
  Future<File?> pickAndCropBoard(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 90,
    );

    if (pickedFile == null) return null;

    if (Platform.isIOS && source == ImageSource.camera) {
      await Future.delayed(const Duration(milliseconds: 600));
    }

    final CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: pickedFile.path,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Căn chỉnh khung bàn cờ',
          toolbarColor: const Color(0xFF5D4037),
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
          hideBottomControls: false,
        ),
        IOSUiSettings(
          title: 'Căn chỉnh khung bàn cờ',
          doneButtonTitle: 'Xong',
          cancelButtonTitle: 'Hủy',
          aspectRatioLockEnabled: false,
          embedInNavigationController: true,
        ),
      ],
    );

    if (croppedFile == null) return null;
    return File(croppedFile.path);
  }
}

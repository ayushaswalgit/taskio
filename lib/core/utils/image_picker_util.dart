import 'package:image_picker/image_picker.dart';

class ImagePickerUtil {
  ImagePickerUtil._();

  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> pickImage(ImageSource source) async {
    return _picker.pickImage(
      source: source,
      imageQuality: 80,
    );
  }
}
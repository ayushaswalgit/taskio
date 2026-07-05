import 'dart:io';

abstract class UploadRepository {
  Future<List<String>> uploadImage(List<File> imageFile);

  Future<String> generateCaption(String imageUrl);
}

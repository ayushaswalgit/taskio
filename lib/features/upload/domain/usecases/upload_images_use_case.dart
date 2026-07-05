import 'dart:io';

import '../repositories/upload_repository.dart';

class UploadImagesUseCase {
  const UploadImagesUseCase(this._repository);

  final UploadRepository _repository;

  Future<List<String>> call(List<File> files) {
    return _repository.uploadImage(files);
  }
}

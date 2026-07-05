import '../repositories/upload_repository.dart';

class GenerateCaptionUseCase {
  const GenerateCaptionUseCase(this._repository);

  final UploadRepository _repository;

  Future<String> call(String imageUrl) {
    return _repository.generateCaption(imageUrl);
  }
}

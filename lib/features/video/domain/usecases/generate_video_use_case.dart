import '../repositories/video_repository.dart';

class GenerateVideoUseCase {
  const GenerateVideoUseCase(this._repository);

  final VideoRepository _repository;

  Future<String> call(List<String> images) {
    return _repository.generateVideo(images);
  }
}

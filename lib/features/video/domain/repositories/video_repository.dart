abstract class VideoRepository {
  /// POST `{ "image": images }` → returns `videoUrl` from JSON.
  Future<String> generateVideo(List<String> images);
}

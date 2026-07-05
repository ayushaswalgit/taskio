import 'package:equatable/equatable.dart';

class VideoState extends Equatable {
  const VideoState({
    this.isLoading = false,
    this.videoUrl = '',
    this.errorMessage = '',
  });

  final bool isLoading;
  final String videoUrl;
  final String errorMessage;

  VideoState copyWith({
    bool? isLoading,
    String? videoUrl,
    String? errorMessage,
    bool clearVideoUrl = false,
    bool clearError = false,
  }) {
    return VideoState(
      isLoading: isLoading ?? this.isLoading,
      videoUrl: clearVideoUrl ? '' : (videoUrl ?? this.videoUrl),
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [isLoading, videoUrl, errorMessage];
}

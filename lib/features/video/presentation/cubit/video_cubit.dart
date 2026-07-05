import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/generate_video_use_case.dart';
import 'video_state.dart';

class VideoCubit extends Cubit<VideoState> {
  VideoCubit({required GenerateVideoUseCase generateVideoUseCase})
      : _generateVideoUseCase = generateVideoUseCase,
        super(const VideoState());

  final GenerateVideoUseCase _generateVideoUseCase;

  Future<void> generateVideo(List<String> images) async {
    if (images.isEmpty) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'No images to generate a video from.',
          clearVideoUrl: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
        clearVideoUrl: true,
      ),
    );

    try {
      final url = await _generateVideoUseCase(images);
      emit(
        state.copyWith(
          isLoading: false,
          videoUrl: url,
          clearError: true,
        ),
      );
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: msg,
          clearVideoUrl: true,
        ),
      );
    }
  }

  /// Clears generated preview when upload flow resets upstream.
  void reset() {
    emit(const VideoState());
  }
}

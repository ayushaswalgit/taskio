import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/generate_caption_use_case.dart';
import '../../domain/usecases/upload_images_use_case.dart';
import 'upload_state.dart';

class UploadCubit extends Cubit<UploadState> {
  UploadCubit({
    required UploadImagesUseCase uploadImagesUseCase,
    required GenerateCaptionUseCase generateCaptionUseCase,
  })  : _uploadImagesUseCase = uploadImagesUseCase,
        _generateCaptionUseCase = generateCaptionUseCase,
        super(const UploadState());

  final UploadImagesUseCase _uploadImagesUseCase;
  final GenerateCaptionUseCase _generateCaptionUseCase;

  void addImage(File file) {
    if (state.selectedFile.length >= 2) return;

    final updated = List<File>.from(state.selectedFile)..add(file);

    emit(
      state.copyWith(
        selectedFile: updated,
        uploadedUrls: const [],
        caption: '',
        errorMessage: '',
        status: UploadStatus.initial,
      ),
    );
  }

  void removeImage(int index) {
    final updated = List<File>.from(state.selectedFile)..removeAt(index);

    emit(
      state.copyWith(
        selectedFile: updated,
        uploadedUrls: const [],
        caption: '',
      ),
    );
  }

  Future<void> upload() async {
    if (state.selectedFile.isEmpty) {
      emit(
        state.copyWith(
          status: UploadStatus.error,
          errorMessage: 'Please pick at least one image.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: UploadStatus.loading,
        caption: '',
        errorMessage: '',
      ),
    );

    try {
      final urls = await _uploadImagesUseCase(state.selectedFile);

      emit(
        state.copyWith(
          status: UploadStatus.success,
          uploadedUrls: urls,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UploadStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> generateCaption() async {
    if (state.uploadedUrls.isEmpty) return;

    emit(
      state.copyWith(
        status: UploadStatus.captionLoading,
        errorMessage: '',
      ),
    );

    try {
      final caption = await _generateCaptionUseCase(state.uploadedUrls.first);

      emit(
        state.copyWith(
          status: UploadStatus.success,
          caption: caption,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UploadStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}

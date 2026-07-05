import 'dart:io';

import 'package:equatable/equatable.dart';

enum UploadStatus { initial, loading, success, error, captionLoading }

class UploadState extends Equatable {
  const UploadState({
    this.status = UploadStatus.initial,
    this.selectedFile = const [],
    this.uploadedUrls = const [],
    this.caption = '',
    this.errorMessage = '',
  });

  final UploadStatus status;
  final List<File> selectedFile;
  final List<String> uploadedUrls;
  final String caption;
  final String errorMessage;

  bool get isLoading => status == UploadStatus.loading;

  bool get isCaptionLoading => status == UploadStatus.captionLoading;

  UploadState copyWith({
    UploadStatus? status,
    List<File>? selectedFile,
    List<String>? uploadedUrls,
    String? caption,
    String? errorMessage,
    bool clearSelectedFile = false,
  }) {
    return UploadState(
      status: status ?? this.status,
      selectedFile: clearSelectedFile ? const [] : (selectedFile ?? this.selectedFile),
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      caption: caption ?? this.caption,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, selectedFile, uploadedUrls, caption, errorMessage];
}

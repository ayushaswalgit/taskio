import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/primary_button.dart';
import '../cubit/video_cubit.dart';
import '../cubit/video_state.dart';
import '../widgets/video_preview.dart';

/// Generate a video from [imageUrls] via [VideoCubit] and preview the result.
///
/// Provide [BlocProvider] for [VideoCubit] above this widget (e.g. at app root).
class VideoGenerationScreen extends StatelessWidget {
  const VideoGenerationScreen({
    super.key,
    required this.imageUrls,
  });

  final List<String> imageUrls;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VideoCubit, VideoState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage.isNotEmpty,
      listener: (context, state) {
        if (state.errorMessage.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage)),
          );
        }
      },
      builder: (context, state) {
        final hasImages = imageUrls.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrimaryButton(
              label: 'Generate Video',
              isLoading: state.isLoading,
              onPressed: (!hasImages || state.isLoading)
                  ? null
                  : () {
                      context.read<VideoCubit>().generateVideo(imageUrls);
                    },
            ),
            if (state.videoUrl.isNotEmpty) ...[
              SizedBox(height: 16.h),
              Text(
                'Preview',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 8.h),
              VideoPreview(videoUrl: state.videoUrl),
            ],
          ],
        );
      },
    );
  }
}

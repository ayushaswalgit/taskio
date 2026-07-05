import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../../video/presentation/cubit/video_cubit.dart';
import '../../../video/presentation/screens/video_generation_screen.dart';
import '../cubit/upload_cubit.dart';
import '../cubit/upload_state.dart';

class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<UploadCubit, UploadState>(
      listenWhen: (previous, current) =>
          current.status == UploadStatus.loading ||
          (previous.uploadedUrls.isNotEmpty && current.uploadedUrls.isEmpty),
      listener: (context, state) {
        context.read<VideoCubit>().reset();
      },
      child: BlocConsumer<UploadCubit, UploadState>(
        listener: (context, state) {
          if (state.status == UploadStatus.error && state.errorMessage.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage.replaceFirst('Exception: ', '')),
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () => _pickImage(context),
                  child: Container(
                    height: 240.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: const Color(0xFFD6DCE5)),
                    ),
                    child: imageGrid(state.selectedFile, context),
                  ),
                ),
                SizedBox(height: 16.h),
                PrimaryButton(
                  label: 'Upload Image',
                  isLoading: state.isLoading,
                  onPressed: state.selectedFile.isEmpty
                      ? null
                      : () {
                          context.read<UploadCubit>().upload();
                        },
                ),
                SizedBox(height: 12.h),
                if (state.uploadedUrls.isNotEmpty) ...[
                  Text(
                    'Uploaded URLs',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 6.h),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: state.uploadedUrls.map((url) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 4.h),
                        child: SelectableText(url),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 16.h),
                  PrimaryButton(
                    label: 'Generate Caption',
                    isLoading: state.isCaptionLoading,
                    onPressed: () => context.read<UploadCubit>().generateCaption(),
                  ),
                  if (state.caption.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6FA),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: const Color(0xFFD6DCE5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Caption',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          SelectableText(
                            state.caption,
                            style: TextStyle(
                              fontSize: 15.sp,
                              height: 1.45,
                              color: const Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  VideoGenerationScreen(imageUrls: state.uploadedUrls),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget imageGrid(List<File> files, BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: files.length < 2 ? files.length + 1 : 2,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
      ),
      itemBuilder: (context, index) {
        if (index == files.length && files.length < 2) {
          return GestureDetector(
            onTap: () => _pickImage(context),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: const Color(0xFFD6DCE5)),
              ),
              child: const Center(child: Icon(Icons.add)),
            ),
          );
        }

        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: Image.file(
                files[index],
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                onTap: () {
                  context.read<UploadCubit>().removeImage(index);
                },
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final navigator = Navigator.of(context);
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (!navigator.mounted) return;
    if (file == null) return;
    context.read<UploadCubit>().addImage(File(file.path));
  }
}

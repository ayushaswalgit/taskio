import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

/// Network video with loading state, aspect ratio, looping, tap play/pause, and progress.
class VideoPreview extends StatefulWidget {
  const VideoPreview({
    super.key,
    required this.videoUrl,
  });

  final String videoUrl;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  VideoPlayerController? _controller;
  String? _initError;

  void _onControllerTick() {
    if (mounted) setState(() {});
  }

  void _setupController() {
    _disposeController();
    _initError = null;

    if (widget.videoUrl.isEmpty) return;

    final uri = Uri.tryParse(widget.videoUrl);
    if (uri == null || (!uri.isScheme('http') && !uri.isScheme('https'))) {
      _initError = 'Invalid video URL.';
      return;
    }

    final controller = VideoPlayerController.networkUrl(uri)
      ..setLooping(true)
      ..addListener(_onControllerTick);

    _controller = controller;

    controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      controller.play();
    }).catchError((Object e) {
      if (!mounted) return;
      setState(() {
        _initError = e.toString();
      });
    });
  }

  void _disposeController() {
    final c = _controller;
    if (c != null) {
      c.removeListener(_onControllerTick);
      c.dispose();
    }
    _controller = null;
  }

  @override
  void initState() {
    super.initState();
    _setupController();
  }

  @override
  void didUpdateWidget(VideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _setupController();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _togglePlayPause() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      c.pause();
    } else {
      c.play();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_initError != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Text(
          _initError!,
          style: TextStyle(color: Colors.red.shade700, fontSize: 13.sp),
        ),
      );
    }

    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      return SizedBox(
        height: 200.h,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final ratio = c.value.aspectRatio;
    final ar = ratio != 0 ? ratio : 16 / 9;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: GestureDetector(
            onTap: _togglePlayPause,
            child: AspectRatio(
              aspectRatio: ar,
              child: Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  VideoPlayer(c),
                  if (!c.value.isPlaying)
                    Container(
                      color: Colors.black26,
                      child: Icon(
                        Icons.play_circle_fill,
                        size: 64.sp,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        VideoProgressIndicator(
          c,
          allowScrubbing: true,
          padding: EdgeInsets.symmetric(vertical: 4.h),
          colors: const VideoProgressColors(
            playedColor: Color(0xFF2563EB),
            bufferedColor: Color(0xFFBFDBFE),
            backgroundColor: Color(0xFFE2E8F0),
          ),
        ),
      ],
    );
  }
}

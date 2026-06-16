import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String? videoUri;
  final List<double> markerTimestamps;
  final ValueChanged<int> onServeChanged;

  const VideoPlayerWidget({
    super.key,
    required this.videoUri,
    required this.markerTimestamps,
    required this.onServeChanged,
  });

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  int _lastTapTime = 0;
  int _currentServeIdx = -1;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  @override
  void didUpdateWidget(VideoPlayerWidget old) {
    super.didUpdateWidget(old);
    if (widget.videoUri != old.videoUri) {
      _controller?.dispose();
      _isInitialized = false;
      _initVideo();
    }
  }

  void _initVideo() {
    if (widget.videoUri == null) return;
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUri!),
    )..initialize().then((_) {
        if (mounted) setState(() => _isInitialized = true);
      });
    _controller!.addListener(_onPlaybackUpdate);
  }

  void _onPlaybackUpdate() {
    if (!mounted || _controller == null || !_controller!.value.isInitialized) {
      return;
    }
    final currentTime = _controller!.value.position.inMilliseconds / 1000.0;
    // Update current serve index based on position
    final markers = widget.markerTimestamps;
    int newIdx = -1;
    for (int i = markers.length - 1; i >= 0; i--) {
      if (currentTime >= markers[i] - 0.3) {
        newIdx = i;
        break;
      }
    }
    if (newIdx != _currentServeIdx) {
      _currentServeIdx = newIdx;
      widget.onServeChanged(newIdx);
    }
  }

  void jumpToServe(int index) {
    if (_controller == null || !_isInitialized) return;
    if (index >= 0 && index < widget.markerTimestamps.length) {
      final time = widget.markerTimestamps[index];
      _controller!.seekTo(Duration(milliseconds: (time * 1000).round()));
    }
  }

  void jumpToPrev() {
    if (_controller == null || !_isInitialized) return;
    final currentTime = _controller!.value.position.inMilliseconds / 1000.0;
    final markers = widget.markerTimestamps;
    if (markers.isEmpty) return;
    int idx = -1;
    for (int i = markers.length - 1; i >= 0; i--) {
      if (markers[i] < currentTime - 0.3) {
        idx = i;
        break;
      }
    }
    if (idx >= 0) jumpToServe(idx);
  }

  void jumpToNext() {
    if (_controller == null || !_isInitialized) return;
    final currentTime = _controller!.value.position.inMilliseconds / 1000.0;
    final markers = widget.markerTimestamps;
    if (markers.isEmpty) return;
    for (int i = 0; i < markers.length; i++) {
      if (markers[i] > currentTime + 0.3) {
        jumpToServe(i);
        return;
      }
    }
  }

  void _handleVideoTap() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastTapTime < 300) {
      // Double tap → toggle play/pause
      if (_controller != null && _isInitialized) {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
        } else {
          _controller!.play();
        }
      }
    }
    _lastTapTime = now;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final videoHeight = screenWidth * 9 / 16;

    return SizedBox(
      width: screenWidth,
      height: videoHeight,
      child: Row(
        children: [
          // Left tap zone
          GestureDetector(
            onTap: jumpToPrev,
            child: Container(
              width: 60,
              color: const Color(0x08FFFFFF),
              child: const Center(
                child: Icon(Icons.arrow_back_ios,
                    color: Color(0x99FF8C00), size: 20),
              ),
            ),
          ),
          // Video
          Expanded(
            child: GestureDetector(
              onTap: _handleVideoTap,
              child: _buildVideoContent(),
            ),
          ),
          // Right tap zone
          GestureDetector(
            onTap: jumpToNext,
            child: Container(
              width: 60,
              color: const Color(0x08FFFFFF),
              child: const Center(
                child: Icon(Icons.arrow_forward_ios,
                    color: Color(0x99FF8C00), size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoContent() {
    if (widget.videoUri == null) {
      return const Center(
        child: Text('点击下方按钮加载视频',
            style: TextStyle(color: Color(0xFF666666), fontSize: 16)),
      );
    }
    if (!_isInitialized || _controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
      );
    }
    return VideoPlayer(_controller!);
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/serve_marker.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/timeline_widget.dart';

// POC-validated serve markers from demo.mp4
const _demoMarkers = [
  ServeMarker(id: 'd_000.2', timestamp: 0.2, confidence: 0.8),
  ServeMarker(id: 'd_064.8', timestamp: 64.8, confidence: 0.4),
  ServeMarker(id: 'd_118.8', timestamp: 118.8, confidence: 0.7),
  ServeMarker(id: 'd_130.4', timestamp: 130.4, confidence: 0.6),
  ServeMarker(id: 'd_166.2', timestamp: 166.2, confidence: 0.8),
  ServeMarker(id: 'd_197.3', timestamp: 197.3, confidence: 0.7),
  ServeMarker(id: 'd_230.3', timestamp: 230.3, confidence: 0.6),
  ServeMarker(id: 'd_259.4', timestamp: 259.4, confidence: 0.7),
  ServeMarker(id: 'd_273.8', timestamp: 273.8, confidence: 0.8),
  ServeMarker(id: 'd_321.9', timestamp: 321.9, confidence: 0.6),
  ServeMarker(id: 'd_366.5', timestamp: 366.5, confidence: 0.6),
  ServeMarker(id: 'd_386.3', timestamp: 386.3, confidence: 0.8),
  ServeMarker(id: 'd_464.1', timestamp: 464.1, confidence: 0.6),
  ServeMarker(id: 'd_533.9', timestamp: 533.9, confidence: 0.8),
  ServeMarker(id: 'd_566.2', timestamp: 566.2, confidence: 0.7),
  ServeMarker(id: 'd_585.2', timestamp: 585.2, confidence: 0.7),
];

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  String? _videoUri;
  List<ServeMarker> _markers = [];
  int _currentServeIndex = -1;
  double _currentTime = 0;
  double _duration = 0;
  bool _isProcessing = false;
  final _picker = ImagePicker();
  final _videoKey = GlobalKey<VideoPlayerWidgetState>();

  @override
  Widget build(BuildContext context) {
    final markerTimestamps = _markers.map((m) => m.timestamp).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            // Content
            Expanded(
              child: _videoUri == null ? _buildEmptyState() : _buildPlayer(markerTimestamps),
            ),
            // Processing overlay
            if (_isProcessing) _buildProcessingOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF333333), width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('BadmintonReplay',
              style: TextStyle(
                  color: Color(0xFFFF8C00),
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
          Row(
            children: [
              TextButton(
                onPressed: _pickVideo,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8C00),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                ),
                child: const Text('选择视频', style: TextStyle(fontSize: 13)),
              ),
              if (_videoUri == null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _loadDemo,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFF8C00),
                    side: const BorderSide(color: Color(0xFFFF8C00)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                  ),
                  child: const Text('Demo', style: TextStyle(fontSize: 13)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏸', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('羽毛球视频回放分析',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('自动识别发球时刻，一键跳转上/下一球',
                style: TextStyle(color: Color(0xFF888888), fontSize: 15),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _pickVideo,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8C00),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('选择视频', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _loadDemo,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF8C00),
                  side: const BorderSide(color: Color(0xFFFF8C00)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child:
                    const Text('加载 Demo', style: TextStyle(fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer(List<double> timestamps) {
    return Column(
      children: [
        VideoPlayerWidget(
          key: _videoKey,
          videoUri: _videoUri,
          markerTimestamps: timestamps,
          onServeChanged: (idx) => setState(() => _currentServeIndex = idx),
        ),
        TimelineWidget(
          currentTime: _currentTime,
          duration: _duration,
          markers: _markers,
          currentServeIndex: _currentServeIndex,
          onJumpToServe: (idx) {
            _videoKey.currentState?.jumpToServe(idx);
            setState(() => _currentServeIndex = idx);
          },
        ),
        _buildInfoBar(),
      ],
    );
  }

  Widget _buildInfoBar() {
    if (_markers.isNotEmpty && _currentServeIndex >= 0 && _currentServeIndex < _markers.length) {
      final ts = _markers[_currentServeIndex].timestamp;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          '第 ${_currentServeIndex + 1}/${_markers.length} 球 | ${_fmtTime(ts)}',
          style: const TextStyle(color: Color(0xFFDDDDDD), fontSize: 14),
        ),
      );
    }
    if (_markers.isNotEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('${"标记点数: "} — 点左右侧跳转',
            style: TextStyle(color: Color(0xFFDDDDDD), fontSize: 14)),
      );
    }
    return GestureDetector(
      onTap: _loadDemo,
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Text('点击加载 Demo 标记',
            style: TextStyle(color: Color(0xFFFF8C00), fontSize: 14)),
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      color: const Color(0xBF000000),
      child: const Center(
        child: Card(
          color: Color(0xFF1E1E3A),
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFFFF8C00)),
                SizedBox(height: 12),
                Text('处理中...',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickVideo() async {
    final xfile = await _picker.pickVideo(source: ImageSource.gallery);
    if (xfile == null) return;
    final uri = xfile.path;

    // Copy to app storage
    final dir = await getApplicationDocumentsDirectory();
    final destPath = p.join(dir.path, 'videos', 'match_${DateTime.now().millisecondsSinceEpoch}.mp4');
    await Directory(p.dirname(destPath)).create(recursive: true);
    await File(uri).copy(destPath);

    setState(() {
      _videoUri = destPath;
      _markers = [];
      _currentServeIndex = -1;
    });

    _showProcessDialog();
  }

  void _loadDemo() {
    setState(() {
      _videoUri = 'https://www.w3schools.com/html/mov_bbb.mp4';
      _markers = List.from(_demoMarkers.take(4));
      _currentServeIndex = -1;
    });
  }

  void _showProcessDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('处理视频'),
        content: const Text('选择发球标记方式：'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _loadDemo();
            },
            child: const Text('加载 Demo 标记'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('稍后处理'),
          ),
        ],
      ),
    );
  }

  String _fmtTime(double s) {
    final m = s ~/ 60;
    final sec = (s % 60).floor();
    return '$m:${sec.toString().padLeft(2, '0')}';
  }
}

import 'package:flutter/material.dart';
import '../models/serve_marker.dart';

class TimelineWidget extends StatelessWidget {
  final double currentTime;
  final double duration;
  final List<ServeMarker> markers;
  final int currentServeIndex;
  final ValueChanged<int> onJumpToServe;

  const TimelineWidget({
    super.key,
    required this.currentTime,
    required this.duration,
    required this.markers,
    required this.currentServeIndex,
    required this.onJumpToServe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          // Time labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _fmtTime(currentTime),
                style: const TextStyle(color: Color(0xFF888888), fontSize: 11),
              ),
              Text(
                _fmtTime(duration),
                style: const TextStyle(color: Color(0xFF888888), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 2),
          // Track
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final trackWidth = constraints.maxWidth;
                return GestureDetector(
                  onTapDown: (details) {
                    if (duration > 0 && markers.isNotEmpty) {
                      final tapX = details.localPosition.dx;
                      // Find nearest marker
                      int nearest = 0;
                      double nearestDist = double.infinity;
                      for (int i = 0; i < markers.length; i++) {
                        final mx =
                            (markers[i].timestamp / duration) * trackWidth;
                        final dist = (mx - tapX).abs();
                        if (dist < nearestDist) {
                          nearestDist = dist;
                          nearest = i;
                        }
                      }
                      if (nearestDist < 30) {
                        onJumpToServe(nearest);
                      }
                    }
                  },
                  child: Stack(
                    children: [
                      // Background track
                      Positioned(
                        left: 0,
                        right: 0,
                        top: (constraints.maxHeight - 3) / 2,
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: const Color(0xFF333333),
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                      ),
                      // Progress fill
                      if (duration > 0)
                        Positioned(
                          left: 0,
                          top: (constraints.maxHeight - 3) / 2,
                          child: Container(
                            width: (currentTime / duration)
                                .clamp(0.0, 1.0) *
                                trackWidth,
                            height: 3,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF8C00),
                              borderRadius: BorderRadius.circular(1.5),
                            ),
                          ),
                        ),
                      // Markers
                      ...markers.asMap().entries.map((entry) {
                        final i = entry.key;
                        final m = entry.value;
                        final x =
                            duration > 0 ? (m.timestamp / duration) * trackWidth : 0.0;
                        final isActive = i == currentServeIndex;
                        return Positioned(
                          left: x - (isActive ? 6 : 4),
                          top: (constraints.maxHeight - (isActive ? 12 : 8)) /
                              2,
                          child: GestureDetector(
                            onTap: () => onJumpToServe(i),
                            child: Container(
                              width: isActive ? 12 : 8,
                              height: isActive ? 12 : 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isActive
                                    ? const Color(0xFFFF8C00)
                                    : const Color(0x80FF8C00),
                                border: Border.all(
                                  color: isActive
                                      ? Colors.white
                                      : const Color(0xCCFF8C00),
                                  width: isActive ? 2 : 1,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      // Current time thumb
                      if (duration > 0)
                        Positioned(
                          left: (currentTime / duration)
                                  .clamp(0.0, 1.0) *
                                  trackWidth -
                              7,
                          top: (constraints.maxHeight - 14) / 2,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFFF8C00),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Info
          if (markers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                currentServeIndex >= 0
                    ? '第 ${currentServeIndex + 1}/${markers.length} 球'
                    : '${markers.length} 球',
                style:
                    const TextStyle(color: Color(0xFFAAAAAA), fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  String _fmtTime(double seconds) {
    final m = seconds ~/ 60;
    final s = (seconds % 60).floor();
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

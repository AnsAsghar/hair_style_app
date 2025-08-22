import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../analytics/analytics_service.dart';
import '../config/env_config.dart';
import '../models/style_models.dart';
import '../../features/preview/preview_controller.dart';
import '../../features/render_hq/hq_render_controller.dart';

class DebugBanner extends ConsumerWidget {
  const DebugBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!EnvConfig.debugMode) {
      return child;
    }

    return Stack(
      textDirection: TextDirection.ltr, // Add explicit text direction
      children: [
        child,
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          right: 10,
          child: _DebugPanel(),
        ),
      ],
    );
  }
}

class _DebugPanel extends ConsumerStatefulWidget {
  @override
  ConsumerState<_DebugPanel> createState() => _DebugPanelState();
}

class _DebugPanelState extends ConsumerState<_DebugPanel> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    if (!_isExpanded) {
      return _buildCollapsedPanel();
    }

    return _buildExpandedPanel();
  }

  Widget _buildCollapsedPanel() {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GestureDetector(
        onTap: () => setState(() => _isExpanded = true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'DEBUG',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedPanel() {
    final previewState = ref.watch(previewControllerProvider);
    final hqState = ref.watch(hqRenderControllerProvider);
    final analyticsEvents = ref.watch(analyticsControllerProvider);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
      width: 300,
      constraints: const BoxConstraints(maxHeight: 400),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'DEBUG PANEL',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _isExpanded = false),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('App State', [
                    'Image: ${previewState.imagePath != null ? "✓" : "✗"}',
                    'Processing: ${previewState.isProcessing ? "Yes" : "No"}',
                    'Style: ${previewState.styleSettings.fadeStyle.displayName}',
                    'Height: ${previewState.styleSettings.height.round()}%',
                  ]),
                  const SizedBox(height: 8),
                  _buildSection('HQ Render', [
                    'Status: ${hqState.status.name}',
                    'Quality: ${hqState.quality.name}',
                    'Progress: ${(hqState.progress * 100).round()}%',
                    'From Cache: ${hqState.fromCache ? "Yes" : "No"}',
                  ]),
                  const SizedBox(height: 8),
                  _buildSection('Performance', [
                    'Last Update: ${_formatTimestamp(previewState.lastUpdateTime)}',
                    'Render Time: ${hqState.status == HQRenderStatus.completed ? "${(hqState.progress * 100).round()}%" : "N/A"}',
                  ]),
                  const SizedBox(height: 8),
                  _buildSection('Analytics (${analyticsEvents.length})', [
                    ...analyticsEvents.take(5).map((event) =>
                        '${event.event.name}: ${_formatTimestamp(event.timestamp)}'),
                    if (analyticsEvents.length > 5)
                      '... and ${analyticsEvents.length - 5} more',
                  ]),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => ref
                              .read(analyticsControllerProvider.notifier)
                              .clearEvents(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 32),
                            textStyle: const TextStyle(fontSize: 10),
                          ),
                          child: const Text('Clear Events'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                item,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontFamily: 'monospace',
                ),
              ),
            )),
      ],
    );
  }

  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) return 'Never';
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inSeconds < 60) {
      return '${diff.inSeconds}s ago';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else {
      return '${diff.inHours}h ago';
    }
  }
}

import 'package:flutter/material.dart';

import '../image_measurement/photo_measurement_screen.dart';
import 'ar_platform_channel.dart';

class LiveArScreen extends StatefulWidget {
  const LiveArScreen({super.key});

  @override
  State<LiveArScreen> createState() => _LiveArScreenState();
}

class _LiveArScreenState extends State<LiveArScreen> {
  DeviceArCapabilities? _caps;
  String _sessionStatus = 'Idle';

  @override
  void initState() {
    super.initState();
    _loadCapabilities();
  }

  Future<void> _loadCapabilities() async {
    final caps = await ArPlatformChannel.detectCapabilities();
    if (mounted) setState(() => _caps = caps);
  }

  Future<void> _launchSession() async {
    final res = await ArPlatformChannel.startArMeasurementSession();
    if (mounted) {
      setState(() => _sessionStatus = res['status']?.toString() ?? 'unknown');
    }
  }

  @override
  Widget build(BuildContext context) {
    final caps = _caps;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Live Camera & AR Capability Detection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                if (caps == null)
                  const LinearProgressIndicator()
                else ...[
                  Chip(label: Text('Active Source: ${caps.activeModeLabel}')),
                  const SizedBox(height: 8),
                  Text('AR World Tracking: ${caps.arSupported ? "Supported" : "Not Available"}'),
                  Text('LiDAR Scanner: ${caps.hasLidar ? "Available" : "Not Present"}'),
                  Text('AR Depth API: ${caps.hasArDepth ? "Supported" : "Not Supported"}'),
                  Text('Apple RoomPlan: ${caps.hasRoomPlan ? "Supported" : "Not Available"}'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: caps.arSupported ? _launchSession : null,
                        icon: const Icon(Icons.view_in_ar),
                        label: const Text('Start Live AR Session'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PhotoMeasurementScreen()),
                        ),
                        icon: const Icon(Icons.photo_camera),
                        label: const Text('Use Photo Calibration Fallback'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Session status: $_sessionStatus', style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

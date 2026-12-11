import 'dart:io';

class ReconstructionResult {
  final String meshPath;
  final String format; // glb, obj, usdz
  final bool isApproximateGeometry;
  final String provenanceNote;

  const ReconstructionResult({
    required this.meshPath,
    required this.format,
    required this.isApproximateGeometry,
    required this.provenanceNote,
  });
}

/// Replaceable interface for single-photo AI-to-3D engines (e.g. TripoSR / Meshy / self-hosted).
abstract class Ai3DProvider {
  String get providerName;
  Future<bool> isConfigured();
  Future<ReconstructionResult> generateFromSinglePhoto(File imageFile);
}

class ConfiguredHttpAi3DProvider implements Ai3DProvider {
  final String endpoint;
  final String? apiKey;

  ConfiguredHttpAi3DProvider({required this.endpoint, this.apiKey});

  @override
  String get providerName => 'External AI-to-3D Endpoint';

  @override
  Future<bool> isConfigured() async => endpoint.isNotEmpty && (apiKey?.isNotEmpty ?? false);

  @override
  Future<ReconstructionResult> generateFromSinglePhoto(File imageFile) async {
    if (!(await isConfigured())) {
      throw StateError(
        'AI-to-3D API key is not configured. Add your provider key in Settings > Cloud Services. '
        'No photos were uploaded.',
      );
    }
    throw UnimplementedError(
      'Connect your licensed single-image 3D API payload mapping here. '
      'All outputs from Mode A MUST be tagged isApproximateGeometry = true.',
    );
  }
}

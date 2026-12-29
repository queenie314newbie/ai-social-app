/// Contract for whatever AI backend backs the "AI Tools" surface.
///
/// Keeping this as an interface means the UI can be exercised in tests with a
/// fake, and the real provider can be swapped in without touching widgets.
abstract class AiService {
  /// Returns a caption describing [prompt].
  ///
  /// Throws [AiServiceException] when the request cannot be fulfilled.
  Future<String> describeImage(String prompt);
}

/// Placeholder implementation until a real provider is wired up.
///
/// This exists so the loading / success / error UI paths are real and testable;
/// it performs no network call.
class MockAiService implements AiService {
  MockAiService({this.latency = const Duration(milliseconds: 600)});

  /// Artificial delay so loading states are visible in the UI.
  final Duration latency;

  @override
  Future<String> describeImage(String prompt) async {
    final String trimmed = prompt.trim();
    await Future<void>.delayed(latency);

    if (trimmed.isEmpty) {
      throw const AiServiceException('Enter a prompt before generating.');
    }

    return 'Mock caption for "$trimmed". '
        'Replace MockAiService with a real AI provider.';
  }
}

/// Error type surfaced to the UI.
class AiServiceException implements Exception {
  const AiServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

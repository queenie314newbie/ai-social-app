import 'package:ai_social_app/services/ai_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockAiService', () {
    test('returns a caption containing the trimmed prompt', () async {
      final MockAiService service = MockAiService(latency: Duration.zero);

      final String caption = await service.describeImage('  a cat on a roof  ');

      expect(caption, contains('"a cat on a roof"'));
    });

    test('throws AiServiceException for an empty prompt', () {
      final MockAiService service = MockAiService(latency: Duration.zero);

      expect(
        () => service.describeImage('   '),
        throwsA(isA<AiServiceException>()),
      );
    });
  });
}

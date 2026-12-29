import 'package:flutter/material.dart';

import '../services/ai_service.dart';

/// Screen hosting the AI tools.
///
/// The button used to be an empty `onPressed` callback. It now drives a real
/// idle -> loading -> success/failure flow against [AiService].
class AiToolsScreen extends StatefulWidget {
  const AiToolsScreen({super.key, this.aiService});

  /// Injectable for tests; defaults to [MockAiService].
  final AiService? aiService;

  @override
  State<AiToolsScreen> createState() => _AiToolsScreenState();
}

enum _Status { idle, loading, success, failure }

class _AiToolsScreenState extends State<AiToolsScreen> {
  final TextEditingController _promptController = TextEditingController();

  late final AiService _aiService;
  _Status _status = _Status.idle;
  String? _caption;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _aiService = widget.aiService ?? MockAiService();
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() {
      _status = _Status.loading;
      _errorMessage = null;
    });

    try {
      final String caption =
          await _aiService.describeImage(_promptController.text);
      if (!mounted) {
        return;
      }
      setState(() {
        _status = _Status.success;
        _caption = caption;
      });
    } on Exception catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _status = _Status.failure;
        _errorMessage = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isLoading = _status == _Status.loading;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('AI Tools', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Describe a photo and let the AI draft the caption.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _promptController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Photo description',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) {
                if (!isLoading) {
                  _generate();
                }
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: isLoading ? null : _generate,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate caption'),
            ),
            const SizedBox(height: 24),
            _buildStatus(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildStatus(ThemeData theme) {
    return switch (_status) {
      _Status.idle => const SizedBox.shrink(),
      _Status.loading => const Center(
          child: Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          ),
        ),
      _Status.success => Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _caption ?? '',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      _Status.failure => Card(
          color: theme.colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _errorMessage ?? 'Something went wrong.',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
    };
  }
}

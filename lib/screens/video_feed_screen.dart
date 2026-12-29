import 'package:flutter/material.dart';

/// TikTok-style vertically paging feed.
class VideoFeedScreen extends StatelessWidget {
  const VideoFeedScreen({super.key});

  static const List<String> _captions = <String>[
    'Sunrise over Nairobi',
    'AI-generated coral reef',
    'Street food, 20:41',
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return PageView.builder(
      // Keeps the current clip when the page is disposed off-screen.
      key: const PageStorageKey<String>('video-feed'),
      scrollDirection: Axis.vertical,
      itemCount: _captions.length,
      itemBuilder: (BuildContext context, int index) {
        return Container(
          color: colorScheme.surfaceContainerHighest,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Decorative: the caption below carries the meaning.
                  ExcludeSemantics(
                    child: Icon(
                      Icons.play_circle_outline,
                      size: 64,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _captions[index],
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Swipe up for the next clip',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

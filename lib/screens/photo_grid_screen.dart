import 'package:flutter/material.dart';

/// Instagram-style photo grid.
class PhotoGridScreen extends StatelessWidget {
  const PhotoGridScreen({super.key});

  static const int _tileCount = 12;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return GridView.builder(
      // Keeps the scroll offset when the page is disposed off-screen.
      key: const PageStorageKey<String>('photo-grid'),
      padding: const EdgeInsets.all(4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: _tileCount,
      itemBuilder: (BuildContext context, int index) {
        return Semantics(
          button: true,
          label: 'Photo ${index + 1}',
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Photo ${index + 1}')),
              );
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                // Decorative: the tile's semantics carry the label.
                child: ExcludeSemantics(
                  child: Icon(Icons.image_outlined, color: colorScheme.primary),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

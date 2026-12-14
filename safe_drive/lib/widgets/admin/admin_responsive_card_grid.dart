import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Wrap-based card grid with automatic column count for the admin dashboard.
class AdminResponsiveCardGrid extends StatelessWidget {
  const AdminResponsiveCardGrid({
    super.key,
    required this.children,
    this.minItemWidth = 220,
    this.maxColumns = 4,
    this.spacing = 12,
    this.runSpacing = 12,
    this.childHeight,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double spacing;
  final double runSpacing;
  final double? childHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (children.isEmpty) {
          return const SizedBox.shrink();
        }

        final available = constraints.maxWidth;
        var columns =
            ((available + spacing) / (minItemWidth + spacing)).floor();
        columns = columns.clamp(1, math.min(maxColumns, children.length));
        final itemWidth =
            (available - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final child in children)
              SizedBox(
                width: itemWidth,
                height: childHeight,
                child: child,
              ),
          ],
        );
      },
    );
  }
}

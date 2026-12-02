import 'package:flutter/widgets.dart';

/// Width classes (Material-3 style, see spec §3.1):
/// compact `< 600`, medium `600–1023`, expanded `>= 1024`.
enum SizeClass { compact, medium, expanded }

SizeClass sizeClassForWidth(double width) {
  if (width < 600) return SizeClass.compact;
  if (width < 1024) return SizeClass.medium;
  return SizeClass.expanded;
}

/// Central responsive helper. Create directly in tests, or via [of] in widgets.
class Responsive {
  final double width;
  final double height;
  final double textScale;

  const Responsive({
    required this.width,
    required this.height,
    required this.textScale,
  });

  factory Responsive.of(BuildContext context) {
    final media = MediaQuery.of(context);
    return Responsive(
      width: media.size.width,
      height: media.size.height,
      textScale: media.textScaler.scale(1.0),
    );
  }

  bool get isPortrait => height >= width;
  bool get isLandscape => !isPortrait;

  SizeClass get sizeClass => sizeClassForWidth(width);
  bool get isCompact => sizeClass == SizeClass.compact;
  bool get isMedium => sizeClass == SizeClass.medium;
  bool get isExpanded => sizeClass == SizeClass.expanded;

  /// 0 on compact (uncapped), 720 on medium, 960 on expanded.
  double get contentMaxWidth {
    switch (sizeClass) {
      case SizeClass.compact:
        return double.infinity;
      case SizeClass.medium:
        return 720;
      case SizeClass.expanded:
        return 960;
    }
  }

  /// `base * textScale` clamped to `0.85–1.3` so fixed-height widgets survive
  /// large system fonts without a `TextScaler(1.0)` lock.
  double resolveFontSize(double base) => base * textScale.clamp(0.85, 1.3);
}

/// Centers [child] and caps it at [maxWidth] (defaults to
/// [Responsive.contentMaxWidth]) for wide screens.
class CenteredContent extends StatelessWidget {
  final Widget child;
  final double? maxWidth;

  const CenteredContent({super.key, required this.child, this.maxWidth});

  @override
  Widget build(BuildContext context) {
    final cap = maxWidth ?? Responsive.of(context).contentMaxWidth;
    if (!cap.isFinite) {
      return Align(alignment: Alignment.topCenter, child: child);
    }

    // Report the capped width to the subtree. Pages size themselves off
    // `MediaQuery.size.width` (230 sites), so without this they keep scaling
    // against the raw panel width even though they are drawn in a 720/960
    // column.
    final media = MediaQuery.of(context);
    final columnWidth = media.size.width > cap ? cap : media.size.width;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: cap),
        child: MediaQuery(
          data: media.copyWith(
            size: Size(columnWidth, media.size.height),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Horizontal padding that grows with the size class.
class ResponsivePadding extends StatelessWidget {
  final Widget child;

  const ResponsivePadding({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final horizontal = r.isCompact ? 20.0 : (r.isMedium ? 32.0 : 48.0);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal),
      child: child,
    );
  }
}

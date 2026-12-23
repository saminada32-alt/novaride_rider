import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Grey placeholder shapes with a soft moving highlight, shown while a screen
/// loads (instead of a lone spinner), so the page keeps its shape and the
/// content appears where the placeholders were.
///
/// With "reduce motion" on, the shapes are shown still.
class Shimmer extends StatefulWidget {
  final Widget child;
  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (still) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(-1.6 + 3.2 * t, -0.3),
            end: Alignment(-0.6 + 3.2 * t, 0.3),
            colors: const [
              Color(0x00FFFFFF),
              Color(0x66FFFFFF),
              Color(0x00FFFFFF),
            ],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}

/// One grey rounded block.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = 8});

  static const color = Color(0xFFE9E9EC);

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// A list row: round picture + two lines of text (the usual shape of a trip,
/// notification, transaction or place).
class SkeletonRow extends StatelessWidget {
  final bool leading;
  final double height;
  const SkeletonRow({super.key, this.leading = true, this.height = 76});

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFEFEFF1)),
    ),
    child: Row(
      children: [
        if (leading) ...[
          const SkeletonBox(width: 44, height: 44, radius: 22),
          const SizedBox(width: 14),
        ],
        const Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 150, height: 14),
              SizedBox(height: 10),
              SkeletonBox(width: 100, height: 11),
            ],
          ),
        ),
        const SizedBox(width: 14),
        const SkeletonBox(width: 48, height: 14),
      ],
    ),
  );
}

/// A whole loading page of [SkeletonRow]s. Drop-in for the old
/// `Center(child: CircularProgressIndicator())` of a list screen.
class SkeletonList extends StatelessWidget {
  final int count;
  final double rowHeight;
  final bool leading;
  final EdgeInsetsGeometry padding;

  const SkeletonList({
    super.key,
    this.count = 7,
    this.rowHeight = 76,
    this.leading = true,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)?.loading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Shimmer(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          itemCount: count,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, _) =>
              SkeletonRow(leading: leading, height: rowHeight),
        ),
      ),
    ),
  );
}

/// Like [SkeletonList] but sized to its content (no scrolling), for places
/// that already sit inside a scroll view, sheet or column.
class SkeletonStack extends StatelessWidget {
  final int count;
  final double rowHeight;
  final bool leading;
  final EdgeInsetsGeometry padding;

  const SkeletonStack({
    super.key,
    this.count = 3,
    this.rowHeight = 76,
    this.leading = true,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)?.loading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Shimmer(
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                SkeletonRow(leading: leading, height: rowHeight),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// A loading page for screens that are a stack of cards or a form rather than
/// a list: a wide header block followed by a few medium blocks.
class SkeletonPage extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  const SkeletonPage({super.key, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)?.loading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Shimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(height: 150, radius: 20),
              SizedBox(height: 18),
              SkeletonBox(width: 140, height: 16),
              SizedBox(height: 12),
              SkeletonBox(height: 72, radius: 16),
              SizedBox(height: 10),
              SkeletonBox(height: 72, radius: 16),
              SizedBox(height: 10),
              SkeletonBox(height: 72, radius: 16),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Skeleton -> content cross-fade, for use inside a ternary:
/// `body: FadeSwitch(child: loading ? const SkeletonList() : content)`.
/// Give the two sides different keys only when their types match.
class FadeSwitch extends StatelessWidget {
  final Widget child;
  const FadeSwitch({super.key, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 220),
    switchInCurve: Curves.easeOut,
    switchOutCurve: Curves.easeIn,
    child: child,
  );
}

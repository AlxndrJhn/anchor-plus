import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/haptics.dart';
import '../motion/springs.dart';
import '../theme/app_typography.dart';
import '../theme/context_extensions.dart';
import '../theme/tokens/anchor_tokens.dart';
import 'expanded_hit_area.dart';
import 'pressable.dart';

class Segment<T> {
  const Segment({
    required this.value,
    required this.label,
    this.icon,
    this.fontFamily,
  });

  final T value;
  final String label;
  final IconData? icon;

  final String? fontFamily;
}

class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final List<Segment<T>> segments;
  final T value;

  /// Null greys the control out and ignores taps.
  final ValueChanged<T>? onChanged;
  final String semanticLabel;

  static const double _trackInset = 4;
  static const double _gap = 4;
  static const double _labelInset = 8;
  static const double _tightLabelInset = 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.anchor;
    final index = segments.indexWhere((s) => s.value == value);
    // Taller with large text.
    final height = math.max(
      AnchorTokens.sizeControlMedium - 8,
      MediaQuery.textScalerOf(
                context,
              ).scale(AppTypography.secondary.fontSize!) *
              1.2 +
          8,
    );
    final onChanged = this.onChanged;
    final control = Semantics(
      label: semanticLabel,
      container: true,
      enabled: onChanged != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.appText.withValues(alpha: 0.07),
          borderRadius: context.appStyle.corners(AnchorTokens.radius2xl),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final spacing = 2 * _trackInset + _gap * (segments.length - 1);
            final widths = _segmentWidths(
              context,
              constraints.maxWidth - spacing,
            );
            final lefts = [
              for (var i = 0; i < widths.length; i++)
                widths.take(i).fold(0.0, (left, width) => left + width + _gap),
            ];
            final row = Padding(
              padding: const EdgeInsets.all(_trackInset),
              child: _buildRow(context, index, height, lefts, widths),
            );
            final rowWidth = widths.fold(spacing, (sum, width) => sum + width);
            if (rowWidth <= constraints.maxWidth + precisionErrorTolerance) {
              return row;
            }
            final selectedCenter = index < 0
                ? 0.0
                : _trackInset + lefts[index] + widths[index] / 2;
            return _ScrollingRow(
              offset: (selectedCenter - constraints.maxWidth / 2).clamp(
                0.0,
                rowWidth - constraints.maxWidth,
              ),
              child: SizedBox(width: rowWidth, child: row),
            );
          },
        ),
      ),
    );
    return onChanged == null
        ? Opacity(opacity: DisabledOpacity.button, child: control)
        : control;
  }

  /// Equal widths when every label fits in one. Otherwise each segment is as
  /// wide as its label plus an equal share of the space left over.
  List<double> _segmentWidths(BuildContext context, double available) {
    final labels = [
      for (final segment in segments) _Label.widthOf(context, segment),
    ];
    final equal = available / segments.length;
    if (labels.every((width) => width + 2 * _labelInset <= equal)) {
      return List.filled(segments.length, equal);
    }
    final labelsWidth = labels.fold(0.0, (sum, width) => sum + width);
    final share = math.max(
      2 * _tightLabelInset,
      (available - labelsWidth) / segments.length,
    );
    return [for (final width in labels) width + share];
  }

  Widget _buildRow(
    BuildContext context,
    int index,
    double height,
    List<double> lefts,
    List<double> widths,
  ) {
    final colors = context.anchor;
    final onChanged = this.onChanged;
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          if (index >= 0)
            AnimatedPositioned(
              duration: context.motion(Spring.snappy.duration),
              curve: Spring.snappy.curve,
              left: lefts[index],
              top: 0,
              bottom: 0,
              width: widths[index],
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.appText,
                  borderRadius: BorderRadius.circular(AnchorTokens.radiusLg),
                  boxShadow: colors.shadowXs,
                ),
              ),
            ),
          Row(
            spacing: _gap,
            children: [
              for (var i = 0; i < segments.length; i++)
                SizedBox(
                  width: widths[i],
                  // Its target reaches over the control's edge.
                  child: MinTapTarget(
                    child: Pressable(
                      style: PressStyle.button,
                      selected: i == index,
                      semanticLabel: segments[i].label,
                      onTap: onChanged == null
                          ? null
                          : () {
                              if (segments[i].value == value) return;
                              Haptics.selection();
                              onChanged(segments[i].value);
                            },
                      child: _Label(
                        segment: segments[i],
                        isSelected: i == index,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Scrolls sideways and keeps the chosen segment in view.
class _ScrollingRow extends StatefulWidget {
  const _ScrollingRow({required this.offset, required this.child});

  final double offset;
  final Widget child;

  @override
  State<_ScrollingRow> createState() => _ScrollingRowState();
}

class _ScrollingRowState extends State<_ScrollingRow> {
  late final _controller = ScrollController(initialScrollOffset: widget.offset);

  @override
  void didUpdateWidget(_ScrollingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.offset == oldWidget.offset) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.isMotionReduced) {
        _controller.jumpTo(widget.offset);
      } else {
        _controller.animateTo(
          widget.offset,
          duration: context.motion(Spring.snappy.duration),
          curve: Spring.snappy.curve,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: context.appStyle.corners(AnchorTokens.radius2xl),
    child: SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: widget.child,
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label({required this.segment, required this.isSelected});

  final Segment<dynamic> segment;
  final bool isSelected;

  static const double _iconGap = 8;

  static TextStyle _styleOf(Segment<dynamic> segment, FontWeight weight) =>
      AppTypography.secondary.copyWith(
        fontFamily: segment.fontFamily,
        fontWeight: weight,
        height: 1.2,
      );

  /// The width when chosen, so the segments don't move as the choice changes.
  static double widthOf(BuildContext context, Segment<dynamic> segment) {
    final painter = TextPainter(
      text: TextSpan(
        text: segment.label,
        style: _styleOf(
          segment,
          MediaQuery.boldTextOf(context) ? FontWeight.bold : FontWeight.w600,
        ),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return segment.icon == null
        ? width
        : width + AnchorTokens.sizeIconSmall + _iconGap;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.anchor;
    final color = isSelected ? colors.appSurface : colors.appMuted;
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (segment.icon != null) ...[
            Icon(segment.icon, size: AnchorTokens.sizeIconSmall, color: color),
            const SizedBox(width: _iconGap),
          ],
          Flexible(
            child: AnimatedDefaultTextStyle(
              duration: context.motion(AnchorTokens.motionDurationFade),
              style: _styleOf(
                segment,
                isSelected ? FontWeight.w600 : FontWeight.w400,
              ).copyWith(color: color),
              child: Text(
                segment.label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

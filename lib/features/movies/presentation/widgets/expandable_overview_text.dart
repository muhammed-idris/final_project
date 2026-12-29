import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';

/// Expandable movie synopsis with inline crimson `"Show More"` / `"Show Less"`
/// trigger faithfully reproducing Screen 3's overview typography.
class ExpandableOverviewText extends StatefulWidget {
  const ExpandableOverviewText({
    super.key,
    required this.overview,
    this.trimLines = 3,
  });

  final String overview;
  final int trimLines;

  @override
  State<ExpandableOverviewText> createState() => _ExpandableOverviewTextState();
}

class _ExpandableOverviewTextState extends State<ExpandableOverviewText> {
  late final TapGestureRecognizer _toggleRecognizer;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _toggleRecognizer = TapGestureRecognizer()..onTap = _toggleExpanded;
  }

  @override
  void dispose() {
    _toggleRecognizer.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() => _isExpanded = !_isExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.overview.trim().isEmpty
        ? 'No synopsis is currently available for this movie.'
        : widget.overview.trim();

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScaler = MediaQuery.textScalerOf(context);
        final textDirection = Directionality.of(context);

        final fullPainter = TextPainter(
          text: TextSpan(text: text, style: AppTextStyles.detailOverview),
          maxLines: widget.trimLines,
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout(maxWidth: constraints.maxWidth);

        if (!fullPainter.didExceedMaxLines) {
          return Text(
            text,
            style: AppTextStyles.detailOverview,
          );
        }

        if (_isExpanded) {
          return Text.rich(
            TextSpan(
              style: AppTextStyles.detailOverview,
              children: [
                TextSpan(text: '$text '),
                TextSpan(
                  text: 'Show Less',
                  style: AppTextStyles.showMoreAction,
                  recognizer: _toggleRecognizer,
                ),
              ],
            ),
          );
        }

        const suffix = '... ';
        const actionLabel = 'Show More';
        final suffixPainter = TextPainter(
          text: const TextSpan(
            children: [
              TextSpan(text: suffix, style: AppTextStyles.detailOverview),
              TextSpan(text: actionLabel, style: AppTextStyles.showMoreAction),
            ],
          ),
          maxLines: 1,
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout(maxWidth: constraints.maxWidth);

        final lineMetrics = fullPainter.computeLineMetrics();
        final lastLine = lineMetrics.last;
        final cutX = (constraints.maxWidth - suffixPainter.width)
            .clamp(0.0, constraints.maxWidth);
        final cutOffset = fullPainter
            .getPositionForOffset(
              Offset(cutX, lastLine.baseline),
            )
            .offset;

        var endIndex = cutOffset.clamp(0, text.length);
        // Avoid slicing mid-word when a clean space boundary is nearby.
        final lastSpace = text.lastIndexOf(' ', endIndex);
        if (lastSpace > (endIndex * 0.7).round()) {
          endIndex = lastSpace;
        }
        final trimmed = text.substring(0, endIndex).trimRight();

        return Text.rich(
          TextSpan(
            style: AppTextStyles.detailOverview,
            children: [
              TextSpan(text: '$trimmed$suffix'),
              TextSpan(
                text: actionLabel,
                style: AppTextStyles.showMoreAction,
                recognizer: _toggleRecognizer,
              ),
            ],
          ),
        );
      },
    );
  }
}

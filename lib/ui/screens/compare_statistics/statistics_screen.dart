import 'dart:math' as math;

import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/styles/wonders_color_extensions.dart';

class CompareStat extends StatefulWidget {
  const CompareStat({
    super.key,
    required this.leftWonder,
    required this.rightWonder,
  });

  final WonderData leftWonder;
  final WonderData rightWonder;

  @override
  State<CompareStat> createState() => _CompareStatState();
}

class _CompareStatState extends State<CompareStat> {
  final PageController _quoteController = PageController(viewportFraction: 0.86);
  int _quotePage = 0;

  @override
  void dispose() {
    _quoteController.dispose();
    super.dispose();
  }

  String _formatYear(int yr) => yr < 0 ? '${yr.abs()} BCE' : '$yr CE';

  String _formatNumber(int n) {
    final s = n.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return n < 0 ? '-${buf.toString()}' : buf.toString();
  }

  int _distanceKm(WonderData a, WonderData b) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(b.lat - a.lat);
    final dLng = _degToRad(b.lng - a.lng);
    final lat1 = _degToRad(a.lat);
    final lat2 = _degToRad(b.lat);
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLng / 2) * math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h));
    return (earthRadiusKm * c).round();
  }

  double _degToRad(double deg) => deg * (math.pi / 180.0);

  String _formatCoord(double lat, double lng) {
    final latDir = lat >= 0 ? 'N' : 'S';
    final lngDir = lng >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(2)}°$latDir · ${lng.abs().toStringAsFixed(2)}°$lngDir';
  }

  String _cityName(WonderData w) {
    final parts = w.regionTitle.split(',');
    return parts.first.trim();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.leftWonder;
    final right = widget.rightWonder;

    final yearsApart = (left.startYr - right.startYr).abs();
    final leftBuildYears = (left.endYr - left.startYr).abs().clamp(1, 9999);
    final rightBuildYears = (right.endYr - right.startYr).abs().clamp(1, 9999);
    final currentYear = DateTime.now().year;
    final leftAge = currentYear - left.startYr;
    final rightAge = currentYear - right.startYr;
    final distanceKm = _distanceKm(left, right);

    final quotes = [
      _QuoteCardData(
        quote: left.pullQuote2.isNotEmpty ? left.pullQuote2 : '${left.pullQuote1Top} ${left.pullQuote1Bottom}'.trim(),
        author: left.pullQuote2Author.isNotEmpty ? left.pullQuote2Author : left.pullQuote1Author,
        bgColor: left.type.bgColor,
      ),
      _QuoteCardData(
        quote: right.pullQuote2.isNotEmpty ? right.pullQuote2 : '${right.pullQuote1Top} ${right.pullQuote1Bottom}'.trim(),
        author: right.pullQuote2Author.isNotEmpty ? right.pullQuote2Author : right.pullQuote1Author,
        bgColor: right.type.bgColor,
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: $styles.colors.offWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(0, $styles.insets.lg, 0, $styles.insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 01 - TIMELINE
          Padding(
            padding: EdgeInsets.symmetric(horizontal: $styles.insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionLabel('01 — TIMELINE'),
                Gap($styles.insets.xs),
                RichText(
                  text: TextSpan(
                    style: $styles.text.titleFont.copyWith(
                      fontSize: 26,
                      color: $styles.colors.black,
                      height: 1.2,
                    ),
                    children: [
                      const TextSpan(text: 'Started '),
                      TextSpan(
                        text: '${_formatNumber(yearsApart)} years',
                        style: TextStyle(color: $styles.colors.accent1),
                      ),
                      const TextSpan(text: ' apart'),
                    ],
                  ),
                ),
                Gap($styles.insets.lg),
                _TimelineChart(
                  left: left,
                  right: right,
                  formatYear: _formatYear,
                ),
              ],
            ),
          ),

          Gap($styles.insets.xl),

          // 02 - BY THE NUMBERS
          Padding(
            padding: EdgeInsets.symmetric(horizontal: $styles.insets.md),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _SectionLabel('02 — BY THE NUMBERS'),
                ),
                Gap($styles.insets.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      left.title.toUpperCase(),
                      style: $styles.text.monoTitleFont.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: left.type.bgColor,
                      ),
                    ),
                    Text(
                      right.title.toUpperCase(),
                      style: $styles.text.monoTitleFont.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: right.type.bgColor,
                      ),
                    ),
                  ],
                ),
                Gap($styles.insets.md),
                _NumberBarRow(
                  label: 'YEARS TO BUILD',
                  leftValueText: _formatNumber(leftBuildYears),
                  rightValueText: _formatNumber(rightBuildYears),
                  leftValue: leftBuildYears.toDouble(),
                  rightValue: rightBuildYears.toDouble(),
                  leftColor: left.type.bgColor,
                  rightColor: right.type.bgColor,
                ),
                Gap($styles.insets.md),
                _NumberBarRow(
                  label: 'AGE TODAY',
                  leftValueText: _formatNumber(leftAge),
                  rightValueText: _formatNumber(rightAge),
                  leftValue: leftAge.toDouble(),
                  rightValue: rightAge.toDouble(),
                  leftColor: left.type.bgColor,
                  rightColor: right.type.bgColor,
                ),
                Gap($styles.insets.md),
                Text(
                  'COMPLETED',
                  style: $styles.text.monoTitleFont.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.5,
                    color: $styles.colors.greyMedium,
                  ),
                ),
                const Gap(6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatYear(left.endYr),
                      style: $styles.text.wonderTitleFont.copyWith(
                        fontSize: 17,
                        color: left.type.bgColor,
                      ),
                    ),
                    Gap($styles.insets.md),
                    Text(
                      _formatYear(right.endYr),
                      style: $styles.text.wonderTitleFont.copyWith(
                        fontSize: 17,
                        color: right.type.bgColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Gap($styles.insets.xl),

          // 03 - DISTANCE
          Padding(
            padding: EdgeInsets.symmetric(horizontal: $styles.insets.md),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all($styles.insets.md),
              decoration: BoxDecoration(
                color: $styles.colors.greyStrong,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel('03 — DISTANCE', color: $styles.colors.offWhite.withValues(alpha: 0.7)),
                  Gap($styles.insets.md),
                  SizedBox(
                    height: 115,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(double.infinity, 115),
                          painter: _DistanceArcPainter(
                            leftColor: left.type.fgColor,
                            rightColor: right.type.fgColor,
                            arcColor: $styles.colors.accent1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: _formatNumber(distanceKm),
                                  style: $styles.text.wonderTitleFont.copyWith(
                                    fontSize: 32,
                                    color: $styles.colors.offWhite,
                                  ),
                                ),
                                TextSpan(
                                  text: ' km',
                                  style: $styles.text.contentFont.copyWith(
                                    fontSize: 14,
                                    color: $styles.colors.offWhite.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gap($styles.insets.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatCoord(left.lat, left.lng),
                        style: $styles.text.monoTitleFont.copyWith(
                          fontSize: 10,
                          color: $styles.colors.offWhite.withValues(alpha: 0.65),
                        ),
                      ),
                      Text(
                        _formatCoord(right.lat, right.lng),
                        style: $styles.text.monoTitleFont.copyWith(
                          fontSize: 10,
                          color: $styles.colors.offWhite.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                  Gap($styles.insets.sm),
                  Text(
                    'As the crow flies, from ${_cityName(left)} to ${_cityName(right)}.',
                    style: $styles.text.contentFont.copyWith(
                      fontSize: 12,
                      color: $styles.colors.offWhite.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Gap($styles.insets.xl),

          // 04 - IN THEIR WORDS (Carousel)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: $styles.insets.md),
            child: _SectionLabel('04 — IN THEIR WORDS'),
          ),
          Gap($styles.insets.md),
          SizedBox(
            height: 205,
            child: PageView.builder(
              controller: _quoteController,
              padEnds: false,
              itemCount: quotes.length,
              onPageChanged: (index) => setState(() => _quotePage = index),
              itemBuilder: (context, index) {
                final q = quotes[index];
                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? $styles.insets.md : $styles.insets.xs,
                    right: index == quotes.length - 1 ? $styles.insets.md : $styles.insets.xs,
                  ),
                  child: Container(
                    padding: EdgeInsets.all($styles.insets.md),
                    decoration: BoxDecoration(
                      color: q.bgColor,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '“',
                          style: $styles.text.quoteFont.copyWith(
                            fontSize: 32,
                            height: 0.9,
                            color: $styles.colors.offWhite.withValues(alpha: 0.55),
                          ),
                        ),
                        const Gap(6),
                        Expanded(
                          child: Center(
                            child: Text(
                              q.quote.toUpperCase(),
                              style: $styles.text.quoteFont.copyWith(
                                fontSize: 14,
                                height: 1.45,
                                letterSpacing: 0.8,
                                color: $styles.colors.offWhite,
                              ),
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (q.author.isNotEmpty) ...[
                          const Gap(8),
                          Text(
                            '— ${q.author.toUpperCase()}',
                            style: $styles.text.monoTitleFont.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.2,
                              color: $styles.colors.offWhite.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Gap($styles.insets.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(quotes.length, (i) {
              final active = i == _quotePage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active ? $styles.colors.black : $styles.colors.greyMedium.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: $styles.text.monoTitleFont.copyWith(
        fontSize: 11,
        letterSpacing: 2.0,
        color: color ?? $styles.colors.greyMedium,
      ),
    );
  }
}

class _TimelineChart extends StatelessWidget {
  const _TimelineChart({
    required this.left,
    required this.right,
    required this.formatYear,
  });

  final WonderData left;
  final WonderData right;
  final String Function(int) formatYear;

  @override
  Widget build(BuildContext context) {
    final minStart = math.min(left.startYr, right.startYr);
    final maxEnd = math.max(left.endYr, right.endYr);
    final minAxis = ((minStart - 100) / 250).floor() * 250;
    final maxAxis = ((maxEnd + 200) / 250).ceil() * 250;
    final span = math.max(1, maxAxis - minAxis);

    double pos(int yr) => ((yr - minAxis) / span).clamp(0.0, 1.0);

    final first = left.startYr <= right.startYr ? left : right;
    final second = left.startYr <= right.startYr ? right : left;

    final ticks = <int>[
      minAxis,
      minAxis + (span * 0.25).round(),
      0,
      minAxis + (span * 0.75).round(),
      maxAxis,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final fStart = pos(first.startYr) * w;
        final fEnd = math.max(fStart + 10, pos(first.endYr) * w);
        final sStart = pos(second.startYr) * w;
        final sEnd = math.max(sStart + 10, pos(second.endYr) * w);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${first.title.toUpperCase()} · ${formatYear(first.startYr)} – ${formatYear(first.endYr)}',
              style: $styles.text.monoTitleFont.copyWith(fontSize: 9.5, color: $styles.colors.greyMedium),
            ),
            const Gap(6),
            SizedBox(
              height: 12,
              width: w,
              child: Stack(
                children: [
                  Positioned(
                    left: fStart,
                    width: fEnd - fStart,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: first.type.bgColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(10),
            SizedBox(
              height: 28,
              width: w,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Positioned(
                    left: sStart,
                    width: sEnd - sStart,
                    top: 6,
                    height: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: second.type.bgColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  Positioned(
                    left: math.min(sEnd + 8, w - 150),
                    top: 0,
                    child: SizedBox(
                      width: 150,
                      child: Text(
                        '${second.title.toUpperCase()} · ${formatYear(second.startYr)}–${formatYear(second.endYr)}',
                        style: $styles.text.monoTitleFont.copyWith(fontSize: 9.5, color: $styles.colors.greyMedium),
                        maxLines: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(8),
            SizedBox(
              height: 20,
              width: w,
              child: CustomPaint(
                painter: _TimelineAxisPainter(
                  ticks: ticks,
                  minAxis: minAxis,
                  span: span,
                  color: $styles.colors.greyMedium.withValues(alpha: 0.45),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ticks
                  .map(
                    (t) => Text(
                      t == 0 ? '0' : formatYear(t),
                      style: $styles.text.monoTitleFont.copyWith(fontSize: 9, color: $styles.colors.greyMedium),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}

class _TimelineAxisPainter extends CustomPainter {
  const _TimelineAxisPainter({
    required this.ticks,
    required this.minAxis,
    required this.span,
    required this.color,
  });

  final List<int> ticks;
  final int minAxis;
  final int span;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;

    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);

    for (final t in ticks) {
      final x = ((t - minAxis) / span).clamp(0.0, 1.0) * size.width;
      final tickH = t == 0 ? 10.0 : 5.0;
      canvas.drawLine(Offset(x, y - tickH), Offset(x, y + tickH), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TimelineAxisPainter oldDelegate) => false;
}

class _NumberBarRow extends StatelessWidget {
  const _NumberBarRow({
    required this.label,
    required this.leftValueText,
    required this.rightValueText,
    required this.leftValue,
    required this.rightValue,
    required this.leftColor,
    required this.rightColor,
  });

  final String label;
  final String leftValueText;
  final String rightValueText;
  final double leftValue;
  final double rightValue;
  final Color leftColor;
  final Color rightColor;

  @override
  Widget build(BuildContext context) {
    final maxVal = math.max(1.0, math.max(leftValue, rightValue));
    final leftRatio = (leftValue / maxVal).clamp(0.08, 1.0);
    final rightRatio = (rightValue / maxVal).clamp(0.08, 1.0);

    return Column(
      children: [
        Text(
          label,
          style: $styles.text.monoTitleFont.copyWith(
            fontSize: 10,
            letterSpacing: 1.5,
            color: $styles.colors.greyMedium,
          ),
        ),
        const Gap(6),
        Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    leftValueText,
                    style: $styles.text.wonderTitleFont.copyWith(
                      fontSize: 17,
                      color: leftColor,
                    ),
                  ),
                  const Gap(8),
                  Flexible(
                    child: FractionallySizedBox(
                      widthFactor: leftRatio,
                      alignment: Alignment.centerRight,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: leftColor,
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(4),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                    child: FractionallySizedBox(
                      widthFactor: rightRatio,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: rightColor,
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                        ),
                      ),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    rightValueText,
                    style: $styles.text.wonderTitleFont.copyWith(
                      fontSize: 17,
                      color: rightColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DistanceArcPainter extends CustomPainter {
  const _DistanceArcPainter({
    required this.leftColor,
    required this.rightColor,
    required this.arcColor,
  });

  final Color leftColor;
  final Color rightColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final leftPt = Offset(size.width * 0.14, size.height * 0.78);
    final rightPt = Offset(size.width * 0.86, size.height * 0.78);
    final ctrlPt = Offset(size.width * 0.50, size.height * 0.04);

    final path = Path()
      ..moveTo(leftPt.dx, leftPt.dy)
      ..quadraticBezierTo(ctrlPt.dx, ctrlPt.dy, rightPt.dx, rightPt.dy);

    final arcPaint = Paint()
      ..color = arcColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    for (final metric in path.computeMetrics()) {
      double d = 0;
      const dash = 4.0;
      const gap = 5.0;
      while (d < metric.length) {
        final end = (d + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(d, end), arcPaint);
        d += dash + gap;
      }
    }

    canvas.drawCircle(
      Offset(size.width * 0.50, size.height * 0.41),
      4.0,
      Paint()..color = arcColor,
    );

    canvas.drawCircle(leftPt, 14, Paint()..color = leftColor.withValues(alpha: 0.25));
    canvas.drawCircle(leftPt, 6, Paint()..color = leftColor);

    canvas.drawCircle(rightPt, 14, Paint()..color = rightColor.withValues(alpha: 0.25));
    canvas.drawCircle(rightPt, 6, Paint()..color = rightColor);
  }

  @override
  bool shouldRepaint(covariant _DistanceArcPainter oldDelegate) => false;
}

class _QuoteCardData {
  const _QuoteCardData({
    required this.quote,
    required this.author,
    required this.bgColor,
  });

  final String quote;
  final String author;
  final Color bgColor;
}

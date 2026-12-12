import 'dart:async';

import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/styles/wonders_color_extensions.dart';
import 'package:wonders/ui/screens/compare_inf/conpare_inf.dart';
import 'package:wonders/ui/screens/compare_statistics/statistics_screen.dart';
import 'package:wonders/ui/wonder_illustrations/common/wonder_illustration.dart';
import 'package:wonders/ui/wonder_illustrations/common/wonder_illustration_config.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  WonderType _leftType = WonderType.colosseum;
  WonderType _rightType = WonderType.petra;

  WonderData _dataFor(WonderType type) => wondersLogic.all.firstWhere((w) => w.type == type);

  void _handleBackPressed() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ScreenPaths.home);
    }
  }

  Future<void> _showWonderPickerModal({required bool isRightSide}) async {
    final otherType = isRightSide ? _leftType : _rightType;
    final initialSelected = isRightSide ? _rightType : _leftType;

    final WonderType? picked = await showModalBottomSheet<WonderType>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CompareWonderPickerModal(
        isRightSide: isRightSide,
        otherWonder: _dataFor(otherType),
        initialSelectedType: initialSelected,
      ),
    );

    if (picked != null && mounted) {
      setState(() {
        if (isRightSide) {
          _rightType = picked;
        } else {
          _leftType = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final leftWonder = _dataFor(_leftType);
    final rightWonder = _dataFor(_rightType);

    final heroHeight = (MediaQuery.of(context).size.height * 0.76).clamp(520.0, 760.0);

    return Scaffold(
      backgroundColor: $styles.colors.offWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: heroHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;

                  return Stack(
                    children: [
                      // Left diagonal panel
                      ClipPath(
                        clipper: const _DiagonalClipper(isLeft: true),
                        child: _CompareSidePanel(
                          wonder: leftWonder,
                          isLeft: true,
                          onChangePressed: () => _showWonderPickerModal(isRightSide: false),
                        ),
                      ),

                      // Right diagonal panel
                      ClipPath(
                        clipper: const _DiagonalClipper(isLeft: false),
                        child: _CompareSidePanel(
                          wonder: rightWonder,
                          isLeft: false,
                          onChangePressed: () => _showWonderPickerModal(isRightSide: true),
                        ),
                      ),

                      // Dashed diagonal divider line
                      IgnorePointer(
                        child: CustomPaint(
                          size: Size(width, height),
                          painter: const _DiagonalDashedLinePainter(),
                        ),
                      ),

                      // Center "VS" badge
                      Center(
                        child: _VsBadge(),
                      ),

                      // Top bar: Back button, COMPARE title, Two-arrows modal button
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: $styles.insets.md, vertical: $styles.insets.sm),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _HeaderCircleBtn(
                                icon: Icons.chevron_left,
                                semanticLabel: $strings.circleButtonsSemanticBack,
                                onPressed: _handleBackPressed,
                              ),
                              Text(
                                'COMPARE',
                                style: $styles.text.titleFont.copyWith(
                                  color: $styles.colors.offWhite,
                                  fontSize: 16,
                                  letterSpacing: 4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              _HeaderCircleBtn(
                                icon: Icons.compare_arrows,
                                semanticLabel: 'Compare options',
                                onPressed: () => _showWonderPickerModal(isRightSide: true),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Statistics & Carousel section overlapping the bottom of the diagonal hero
            Transform.translate(
              offset: const Offset(0, -24),
              child: CompareStat(
                leftWonder: leftWonder,
                rightWonder: rightWonder,
              ),
            ),

            // Did You Know informational card
            Padding(
              padding: EdgeInsets.fromLTRB(
                $styles.insets.md,
                $styles.insets.sm,
                $styles.insets.md,
                $styles.insets.lg,
              ),
              child: const Center(child: DidYouKnowSection()),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareSidePanel extends StatelessWidget {
  const _CompareSidePanel({
    required this.wonder,
    required this.isLeft,
    required this.onChangePressed,
  });

  final WonderData wonder;
  final bool isLeft;
  final VoidCallback onChangePressed;

  @override
  Widget build(BuildContext context) {
    final bgColor = wonder.type.bgColor;

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: bgColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background photo from project assets
          Align(
            alignment: isLeft ? Alignment.topLeft : Alignment.bottomRight,
            child: FractionallySizedBox(
              widthFactor: 0.75,
              heightFactor: 0.65,
              child: Opacity(
                opacity: 0.25,
                child: Image.asset(
                  wonder.type.photo1,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Color gradient overlay for contrast
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: isLeft ? Alignment.topCenter : Alignment.bottomCenter,
                end: isLeft ? Alignment.bottomCenter : Alignment.topCenter,
                colors: [
                  bgColor.withValues(alpha: 0.55),
                  bgColor.withValues(alpha: 0.92),
                ],
              ),
            ),
          ),

          // Wonder illustration from project assets
          Positioned(
            left: isLeft ? -20 : null,
            right: isLeft ? null : -10,
            bottom: isLeft ? -10 : null,
            top: isLeft ? null : 70,
            width: MediaQuery.of(context).size.width * 0.56,
            height: MediaQuery.of(context).size.height * 0.38,
            child: IgnorePointer(
              child: WonderIllustration(
                wonder.type,
                config: WonderIllustrationConfig.mg(isShowing: true),
              ),
            ),
          ),

          // Text content + CHANGE button
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: $styles.insets.md),
              child: Align(
                alignment: isLeft ? const Alignment(-1.0, -0.35) : const Alignment(1.0, 0.52),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.48,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                    children: [
                      // Location badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          wonder.regionTitle.toUpperCase(),
                          style: $styles.text.monoTitleFont.copyWith(
                            color: $styles.colors.offWhite,
                            fontSize: 10,
                            letterSpacing: 1.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Gap($styles.insets.xs),

                      // Title
                      Text(
                        wonder.title,
                        textAlign: isLeft ? TextAlign.left : TextAlign.right,
                        style: $styles.text.wonderTitleFont.copyWith(
                          color: $styles.colors.offWhite,
                          fontSize: 32,
                          height: 1.05,
                        ),
                      ),
                      const Gap(4),

                      // Description / subtitle
                      Text(
                        wonder.subTitle,
                        textAlign: isLeft ? TextAlign.left : TextAlign.right,
                        style: $styles.text.contentFont.copyWith(
                          color: $styles.colors.offWhite.withValues(alpha: 0.85),
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Gap($styles.insets.sm),

                      // CHANGE pill button
                      OutlinedButton.icon(
                        onPressed: onChangePressed,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: $styles.colors.offWhite,
                          side: BorderSide(color: $styles.colors.offWhite.withValues(alpha: 0.6)),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          backgroundColor: Colors.black.withValues(alpha: 0.15),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                        label: Text(
                          'CHANGE',
                          style: $styles.text.btn.copyWith(
                            fontSize: 11,
                            letterSpacing: 1.4,
                            color: $styles.colors.offWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCircleBtn extends StatelessWidget {
  const _HeaderCircleBtn({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: 0.25),
            border: Border.all(color: $styles.colors.offWhite.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, color: $styles.colors.offWhite, size: 22),
        ),
      ),
    );
  }
}

class _VsBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: $styles.colors.offWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(5),
      child: CustomPaint(
        painter: _DashedCirclePainter(color: const Color(0xFFD6A88C)),
        child: Center(
          child: Text(
            'VS',
            style: $styles.text.quoteFont.copyWith(
              color: $styles.colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _DiagonalClipper extends CustomClipper<Path> {
  const _DiagonalClipper({required this.isLeft});
  final bool isLeft;

  @override
  Path getClip(Size size) {
    final topX = size.width * 0.62;
    final bottomX = size.width * 0.38;
    final path = Path();
    if (isLeft) {
      path
        ..moveTo(0, 0)
        ..lineTo(topX, 0)
        ..lineTo(bottomX, size.height)
        ..lineTo(0, size.height)
        ..close();
    } else {
      path
        ..moveTo(topX, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(bottomX, size.height)
        ..close();
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _DiagonalClipper oldClipper) => oldClipper.isLeft != isLeft;
}

class _DiagonalDashedLinePainter extends CustomPainter {
  const _DiagonalDashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.62, 0);
    final end = Offset(size.width * 0.38, size.height);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;

    final totalLength = (end - start).distance;
    final direction = (end - start) / totalLength;
    const dashLen = 5.0;
    const gapLen = 5.0;
    double dist = 0;
    while (dist < totalLength) {
      final p1 = start + direction * dist;
      final p2 = start + direction * (dist + dashLen).clamp(0.0, totalLength);
      canvas.drawLine(p1, p2, paint);
      dist += dashLen + gapLen;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const dashCount = 36;
    const dashAngle = (2 * pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * dashAngle;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashAngle * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) => oldDelegate.color != color;
}

/// Bottom modal sheet matching Image 2 & Image 3
class _CompareWonderPickerModal extends StatefulWidget {
  const _CompareWonderPickerModal({
    required this.isRightSide,
    required this.otherWonder,
    required this.initialSelectedType,
  });

  final bool isRightSide;
  final WonderData otherWonder;
  final WonderType initialSelectedType;

  @override
  State<_CompareWonderPickerModal> createState() => _CompareWonderPickerModalState();
}

class _CompareWonderPickerModalState extends State<_CompareWonderPickerModal> {
  late WonderType _selectedType = widget.initialSelectedType;
  bool _showSameWonderToast = false;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _triggerSameWonderNotification() {
    _toastTimer?.cancel();
    setState(() => _showSameWonderToast = true);
    _toastTimer = Timer(const Duration(seconds: 2, milliseconds: 500), () {
      if (mounted) setState(() => _showSameWonderToast = false);
    });
  }

  // Ordered manually to match Image 2 & Image 3
  static const List<_ManualWonderCardInfo> _cards = [
    _ManualWonderCardInfo(
      type: WonderType.pyramidsGiza,
      title: 'Pyramids of\nGiza',
      buttonTitle: 'Pyramids of Giza',
      desc: 'CAIRO, EGYPT',
      bgColor: Color(0xFF16184D),
      arcColor: Color(0xFF2B317A),
    ),
    _ManualWonderCardInfo(
      type: WonderType.greatWall,
      title: 'The Great Wall',
      buttonTitle: 'The Great Wall',
      desc: 'CHINA',
      bgColor: Color(0xFF642828),
      arcColor: Color(0xFF6D6237),
    ),
    _ManualWonderCardInfo(
      type: WonderType.petra,
      title: 'Petra',
      buttonTitle: 'Petra',
      desc: "MA'AN, JORDAN",
      bgColor: Color(0xFF444B9B),
      arcColor: Color(0xFF282E73),
    ),
    _ManualWonderCardInfo(
      type: WonderType.colosseum,
      title: 'Colosseum',
      buttonTitle: 'Colosseum',
      desc: 'ROME, ITALY',
      bgColor: Color(0xFF1E736D),
      arcColor: Color(0xFF3E8D87),
    ),
    _ManualWonderCardInfo(
      type: WonderType.chichenItza,
      title: 'Chichen Itza',
      buttonTitle: 'Chichen Itza',
      desc: 'YUCATAN, MEXICO',
      bgColor: Color(0xFF164F2A),
      arcColor: Color(0xFF667B5A),
    ),
    _ManualWonderCardInfo(
      type: WonderType.machuPicchu,
      title: 'Machu Picchu',
      buttonTitle: 'Machu Picchu',
      desc: 'CUSCO REGION, PERU',
      bgColor: Color(0xFF0E4064),
      arcColor: Color(0xFF567F98),
    ),
    _ManualWonderCardInfo(
      type: WonderType.tajMahal,
      title: 'Taj Mahal',
      buttonTitle: 'Taj Mahal',
      desc: 'AGRA, INDIA',
      bgColor: Color(0xFFC96454),
      arcColor: Color(0xFF7D3B32),
    ),
    _ManualWonderCardInfo(
      type: WonderType.christRedeemer,
      title: 'Christ the\nRedeemer',
      buttonTitle: 'Christ the Redeemer',
      desc: 'RIO DE JANEIRO,\nBRAZIL',
      bgColor: Color(0xFF1C4D46),
      arcColor: Color(0xFF8E6352),
    ),
  ];

  _ManualWonderCardInfo get _selectedCard => _cards.firstWhere((c) => c.type == _selectedType);

  @override
  Widget build(BuildContext context) {
    final sideLabel = widget.isRightSide ? 'RIGHT SIDE' : 'LEFT SIDE';

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: $styles.colors.offWhite,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            $styles.insets.md,
            $styles.insets.sm,
            $styles.insets.md,
            $styles.insets.md + MediaQuery.of(context).padding.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Gap($styles.insets.sm),

            // Modal header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sideLabel,
                        style: $styles.text.monoTitleFont.copyWith(
                          fontSize: 11,
                          letterSpacing: 1.8,
                          color: $styles.colors.greyMedium,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        'Compare ${widget.otherWonder.title}\nwith...',
                        style: $styles.text.titleFont.copyWith(
                          fontSize: 22,
                          height: 1.2,
                          color: $styles.colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black.withValues(alpha: 0.15)),
                    ),
                    child: Icon(Icons.close, size: 20, color: $styles.colors.black),
                  ),
                ),
              ],
            ),
            Gap($styles.insets.md),

            // 2-column grid of 8 wonder cards
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.75,
              ),
              itemBuilder: (context, index) {
                final card = _cards[index];
                final isOtherSide = card.type == widget.otherWonder.type;
                final isSelected = card.type == _selectedType;

                return _WonderPickerCard(
                  info: card,
                  isSelected: isSelected,
                  onTap: isOtherSide
                      ? _triggerSameWonderNotification
                      : () => setState(() => _selectedType = card.type),
                );
              },
            ),
            Gap($styles.insets.md),

            // Bottom action button showing selected wonder title
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_selectedType),
              style: ElevatedButton.styleFrom(
                backgroundColor: $styles.colors.black,
                foregroundColor: $styles.colors.offWhite,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const StadiumBorder(),
                elevation: 0,
              ),
              child: Text(
                'Compare with ${_selectedCard.buttonTitle}',
                style: $styles.text.contentFont.copyWith(
                  color: $styles.colors.offWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
              ],
            ),
          ),
        ),
        Positioned(
          left: $styles.insets.md,
          right: $styles.insets.md,
          bottom: $styles.insets.md + MediaQuery.of(context).padding.bottom,
          child: IgnorePointer(
            ignoring: !_showSameWonderToast,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: _showSameWonderToast ? 1.0 : 0.0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: $styles.colors.greyStrong,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: $styles.colors.offWhite, size: 18),
                    const Gap(10),
                    Expanded(
                      child: Text(
                        'Vous ne pouvez pas choisir la même chose',
                        style: $styles.text.contentFont.copyWith(
                          color: $styles.colors.offWhite,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ManualWonderCardInfo {
  const _ManualWonderCardInfo({
    required this.type,
    required this.title,
    required this.buttonTitle,
    required this.desc,
    required this.bgColor,
    required this.arcColor,
  });

  final WonderType type;
  final String title;
  final String buttonTitle;
  final String desc;
  final Color bgColor;
  final Color arcColor;
}

class _WonderPickerCard extends StatelessWidget {
  const _WonderPickerCard({
    required this.info,
    required this.isSelected,
    required this.onTap,
  });

  final _ManualWonderCardInfo info;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: isSelected ? const EdgeInsets.all(2) : EdgeInsets.zero,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: isSelected ? Border.all(color: $styles.colors.black, width: 2) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 11 : 12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background color + decorative arc matching Image 3
              ColoredBox(color: info.bgColor),
              CustomPaint(
                painter: _CardArcPainter(arcColor: info.arcColor),
              ),

              // Title & Description in a Column widget
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.title,
                      style: $styles.text.wonderTitleFont.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.1,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      info.desc,
                      style: $styles.text.monoTitleFont.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 8.5,
                        letterSpacing: 0.8,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Top-right badge: Checkmark if selected
              if (isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: $styles.colors.offWhite,
                    ),
                    child: Icon(Icons.check, size: 14, color: $styles.colors.black),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardArcPainter extends CustomPainter {
  const _CardArcPainter({required this.arcColor});
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    // Curved U-arc on the right side matching Image 3
    final rect = Rect.fromLTWH(
      size.width * 0.52,
      -size.height * 0.45,
      size.width * 0.65,
      size.height * 1.22,
    );
    canvas.drawArc(rect, 0.15, 3.0, false, paint);
  }

  @override
  bool shouldRepaint(covariant _CardArcPainter oldDelegate) => oldDelegate.arcColor != arcColor;
}

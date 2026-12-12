import 'package:wonders/common_libs.dart';

class DidYouKnowSection extends StatelessWidget {
  const DidYouKnowSection({super.key});

  static const Color _bgColor = Color(0xFFF8EDE6);
  static const Color _teal = Color(0xFF197C76);
  static const Color _indigo = Color(0xFF414A9F);
  static const Color _headerColor = Color(0xFF2E3B4E);
  static const Color _bodyColor = Color(0xFF5B6B7A);
  static const Color _dividerColor = Color(0xFFE4D8CF);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '05 \u2013 DID YOU KNOW',
            style: $styles.text.monoTitleFont.copyWith(
              color: _headerColor,
              fontSize: 9,
              letterSpacing: 3,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          const _InfoItem(
            iconColor: _teal,
            letter: 'C',
            text:
                'It was used for gladiatorial contests and public spectacles including animal hunts, executions, reenactments of famous battles, and dramas based on Roman mythology, and mock sea battles.',
          ),
          const Padding(
            padding: EdgeInsets.only(left: 48),
            child: Divider(height: 24, thickness: 1, color: _dividerColor),
          ),
          const _InfoItem(
            iconColor: _indigo,
            letter: 'P',
            text:
                'They were particularly skillful in harvesting rainwater, agriculture and stone carving.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _PillButton(
                  label: 'Explore Colosseum',
                  color: _teal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PillButton(
                  label: 'Explore Petra',
                  color: _indigo,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.iconColor,
    required this.letter,
    required this.text,
  });

  final Color iconColor;
  final String letter;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: iconColor,
          ),
          child: Text(
            letter,
            style: $styles.text.contentFont.copyWith(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: $styles.text.contentFont.copyWith(
              color: DidYouKnowSection._bodyColor,
              fontSize: 11,
              height: 17 / 11,
            ),
          ),
        ),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: $styles.text.btn.copyWith(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

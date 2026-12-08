import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

import '../models/agency_level.dart';
import '../providers/agency_level_provider.dart';

class AgencyLevelScreen extends ConsumerWidget {
  final int agencyId;

  const AgencyLevelScreen({super.key, required this.agencyId});

  static const _bg = Color(0xFF2A0A55);
  static const _card = Color(0xFF1B0638);
  static const _pink = Color(0xFFE91E8C);
  static const _gold = Color(0xFFFFD54F);
  static const _yellowBorder = Color(0xFFFFC107);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(agencyLevelProvider(agencyId));

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 0),
              child: Row(
                children: [
                  AppBarBackButton(
                    btnColor: Colors.white,
                    btnBgColor: Colors.white.withValues(alpha: 0.12),
                  ),
                  const Expanded(
                    child: AppText(
                      'Agency Rules & Levels',
                      textAlign: TextAlign.center,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: _gold),
                ),
                error: (error, _) => ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 40),
                    Icon(Icons.error_outline, color: Colors.red.shade300, size: 42),
                    const SizedBox(height: 12),
                    AppText(
                      error.toString(),
                      textAlign: TextAlign.center,
                      color: Colors.white70,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () =>
                          ref.read(agencyLevelProvider(agencyId).notifier).refresh(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
                data: (info) => RefreshIndicator(
                  color: _gold,
                  onRefresh: () =>
                      ref.read(agencyLevelProvider(agencyId).notifier).refresh(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
                    children: [
                      _rulesSection(info.rules),
                      const SizedBox(height: 18),
                      _hostMedalSection(info.medalList),
                      const SizedBox(height: 18),
                      _levelSection(info),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rulesSection(List<AgencyLevelRule> rules) {
    return Column(
      children: [
        _ribbonBanner('Rules', _pink),
        const SizedBox(height: 12),
        if (rules.isEmpty)
          const AppText(
            'No rules available',
            color: Colors.white70,
            fontSize: 13,
          )
        else
          ...List.generate(rules.length, (index) {
            final rule = rules[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    '${index + 1}.',
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          height: 1.35,
                        ),
                        children: [
                          TextSpan(
                            text: '${rule.title}: ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: rule.description,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _hostMedalSection(List<AgencyMedal> medals) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 18, 10, 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _yellowBorder, width: 1.4),
      ),
      child: Column(
        children: [
          Transform.translate(
            offset: const Offset(0, -28),
            child: _ribbonBanner('HOST MEDAL', _gold, textColor: Colors.black87),
          ),
          Transform.translate(
            offset: const Offset(0, -12),
            child: medals.isEmpty
                ? const AppText(
                    'No medals available',
                    color: Colors.white70,
                    fontSize: 13,
                  )
                : SizedBox(
                    height: 118,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: medals.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        return _medalCard(medals[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _medalCard(AgencyMedal medal) {
    final colors = _medalColors(medal.level);
    return Container(
      width: 86,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF120428),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.$1.withValues(alpha: 0.55)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [colors.$1, colors.$2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              _medalIcon(medal.level),
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            'level ${medal.level}',
            color: _gold,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          AppText(
            medal.shortLabel.toLowerCase(),
            color: Colors.white70,
            fontSize: 10,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _levelSection(AgencyLevelInfo info) {
    final current = info.currentLevel;
    final targets = info.targetList;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _pink, width: 1.4),
      ),
      child: Column(
        children: [
          Transform.translate(
            offset: const Offset(0, -28),
            child: _ribbonBanner('Level (for reference only)', _pink),
          ),
          Transform.translate(
            offset: const Offset(0, -10),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white24,
                      backgroundImage: current.owner.image.isNotEmpty
                          ? NetworkImage(current.owner.image)
                          : null,
                      child: current.owner.image.isEmpty
                          ? const Icon(Icons.person, color: Colors.white70)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            current.agencyName.isNotEmpty
                                ? '⭐ ${current.agencyName}'
                                : 'Agency',
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          AppText(
                            'current level: ${current.level}  Current points: ${_formatNumber(current.currentPoints)}',
                            color: _gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _progressTrack(current, targets),
                const SizedBox(height: 18),
                _bonusTable(targets),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressTrack(
    AgencyCurrentLevel current,
    List<AgencyLevelTarget> targets,
  ) {
    final nodes = targets.isEmpty
        ? <AgencyLevelTarget>[]
        : (targets.length <= 4 ? targets : targets.take(4).toList());

    if (nodes.isEmpty) {
      return const AppText(
        'No level targets',
        color: Colors.white54,
        fontSize: 12,
      );
    }

    final maxRevenue = nodes
        .map((t) => double.tryParse(t.revenueTarget) ?? 0)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final points = current.currentPoints.toDouble();
    final progress = maxRevenue <= 0
        ? 0.0
        : (points / maxRevenue).clamp(0.0, 1.0);

    return Column(
      children: [
        SizedBox(
          height: 18,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0220),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_pink, _gold],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final target in nodes)
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: target.isCompleted || target.isCurrent
                            ? _gold
                            : const Color(0xFF3A1A6A),
                        border: Border.all(color: _gold, width: 1.5),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final target in nodes)
              Expanded(
                child: AppText(
                  target.revenueDisplay,
                  textAlign: TextAlign.center,
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _bonusTable(List<AgencyLevelTarget> targets) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF120428),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF23074A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 4,
                  child: AppText(
                    'Final Level',
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: AppText(
                    'Host Bonus',
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (targets.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: AppText(
                'No bonus levels',
                color: Colors.white54,
                fontSize: 12,
              ),
            )
          else
            ...targets.map((target) => _bonusRow(target)),
        ],
      ),
    );
  }

  Widget _bonusRow(AgencyLevelTarget target) {
    final commission = double.tryParse(target.commissionPercentage) ?? 0;
    final commissionLabel = commission == commission.roundToDouble()
        ? '${commission.toInt()}%'
        : '$commission%';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: AppText(
              '${target.displayLevelLabel} (${target.revenueDisplay})',
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            flex: 6,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                    children: [
                      TextSpan(
                        text: commissionLabel,
                        style: const TextStyle(
                          color: _gold,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const TextSpan(text: ' extra share'),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.card_giftcard,
                      color: _gold,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    AppText(
                      target.bonus,
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
                if (target.isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _pink.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _pink),
                    ),
                    child: const AppText(
                      'Current',
                      color: _pink,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (target.isCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const AppText(
                      'Done',
                      color: _gold,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ribbonBanner(
    String text,
    Color color, {
    Color textColor = Colors.white,
  }) {
    return CustomPaint(
      painter: _RibbonPainter(color),
      child: Container(
        constraints: const BoxConstraints(minWidth: 180),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        child: AppText(
          text,
          textAlign: TextAlign.center,
          color: textColor,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      ),
    );
  }

  (Color, Color) _medalColors(int level) {
    switch (level) {
      case 1:
        return (const Color(0xFFCD7F32), const Color(0xFF8B4513));
      case 2:
        return (const Color(0xFFC0C0C0), const Color(0xFF6E6E6E));
      case 3:
        return (const Color(0xFFFFD700), const Color(0xFFB8860B));
      case 4:
        return (const Color(0xFF4FC3F7), const Color(0xFF1565C0));
      default:
        return (const Color(0xFFE040FB), const Color(0xFF7B1FA2));
    }
  }

  IconData _medalIcon(int level) {
    switch (level) {
      case 1:
      case 2:
      case 3:
        return Icons.military_tech;
      case 4:
        return Icons.diamond;
      default:
        return Icons.workspace_premium;
    }
  }

  String _formatNumber(num value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }
}

class _RibbonPainter extends CustomPainter {
  final Color color;

  _RibbonPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(14, 0)
      ..lineTo(size.width - 14, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width - 14, size.height)
      ..lineTo(14, size.height)
      ..lineTo(0, size.height / 2)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) =>
      oldDelegate.color != color;
}

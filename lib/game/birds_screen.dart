import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'game_config.dart';
import 'game_state.dart';
import 'pixel_sprites.dart';

class BirdsScreen extends StatefulWidget {
  const BirdsScreen({
    super.key,
    required this.selectedBird,
    required this.selectedMap,
    required this.totalHearts,
  });

  final BirdSkin selectedBird;
  final GameMap selectedMap;
  final int totalHearts;

  @override
  State<BirdsScreen> createState() => _BirdsScreenState();
}

class _BirdsScreenState extends State<BirdsScreen> {
  late BirdSkin _currentSelection;
  String? _lockedHint;

  @override
  void initState() {
    super.initState();
    _currentSelection = widget.selectedBird;
  }

  @override
  Widget build(BuildContext context) {
    final int totalHearts = widget.totalHearts;
    final int unlockedCount = BirdSkin.values
        .where((BirdSkin s) => HeartProgression.isBirdUnlocked(s, totalHearts))
        .length;
    final BirdSkin recommended = widget.selectedMap.recommendedBird;

    return Scaffold(
      backgroundColor: const Color(0xFFEEF7FF),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: GameColors.panelBorder.withValues(alpha: 0.14),
                    width: 1.5,
                  ),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120F2744),
                    offset: Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Material(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () =>
                              Navigator.of(context).pop(_currentSelection),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                  color: GameColors.brandNavy,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Back',
                                  style: TextStyle(
                                    color: GameColors.brandNavy,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'BIRD GARAGE',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: GameColors.brandNavy,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              '$unlockedCount/${BirdSkin.values.length} Unlocked · Unique Flight Capabilities',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: GameColors.heartRed.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              color: GameColors.heartRed,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$totalHearts',
                              style: const TextStyle(
                                color: GameColors.heartRed,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Active Map Recommendation Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      'Map #${widget.selectedMap.stageNumber} ${widget.selectedMap.label} (${widget.selectedMap.biomeName}) · Best Match: ${recommended.label} (+Home Turf Bonus)',
                      style: const TextStyle(
                        color: Color(0xFF166534),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_lockedHint != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: GameColors.brandNavy,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _lockedHint!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final int crossAxisCount =
                      constraints.maxWidth >= 720 ? 2 : 1;
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 244,
                    ),
                    itemCount: BirdSkin.values.length,
                    itemBuilder: (BuildContext context, int index) {
                      final BirdSkin skin = BirdSkin.values[index];
                      final bool unlocked =
                          HeartProgression.isBirdUnlocked(skin, totalHearts);
                      final bool selected =
                          unlocked && skin == _currentSelection;
                      final bool isMapBest =
                          skin == widget.selectedMap.recommendedBird;
                      final int req = skin.unlockHearts;
                      final int remaining = math.max(0, req - totalHearts);
                      final double progress = req <= 0
                          ? 1.0
                          : (totalHearts / req).clamp(0.0, 1.0);

                      // Normalized bars 0..1
                      final double glideScore =
                          ((1.15 - skin.gravityScale) / 0.40).clamp(0.25, 1.0);
                      final double speedScore =
                          ((skin.speedScale - 0.85) / 0.30).clamp(0.25, 1.0);
                      final double agilityScore =
                          ((1.05 - skin.hitRadiusScale) / 0.24).clamp(0.25, 1.0);
                      final double magnetScore =
                          ((skin.heartMagnetScale - 0.85) / 0.75)
                              .clamp(0.25, 1.0);

                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            if (!unlocked) {
                              setState(() {
                                _lockedHint =
                                    'Need $remaining more ♥ ($totalHearts/$req ♥) to unlock ${skin.label}!';
                              });
                              return;
                            }
                            setState(() {
                              _currentSelection = skin;
                              _lockedHint = null;
                            });
                            Navigator.of(context).pop(skin);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? GameColors.accentSky
                                    : (isMapBest
                                        ? const Color(0xFF22C55E)
                                        : GameColors.panelBorder
                                            .withValues(alpha: 0.14)),
                                width: selected || isMapBest ? 2.0 : 1.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x140F2744),
                                  blurRadius: 14,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 68,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        color: skin.accentGlow
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: skin.primaryMid
                                              .withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: CustomPaint(
                                        painter: BirdPreviewPainter(skin: skin),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  skin.label,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: GameColors.brandNavy,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                req == 0 ? 'Starter' : '$req ♥',
                                                style: TextStyle(
                                                  color: unlocked
                                                      ? GameColors.pipeMid
                                                      : GameColors.heartRed,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${skin.role} · Home: ${skin.homeBiomeName}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFF475569),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          if (isMapBest)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFDCFCE7),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                '★ BEST FOR CURRENT MAP',
                                                style: TextStyle(
                                                  color: Color(0xFF15803D),
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  skin.capabilitySummary,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF334155),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _StatBar(
                                        label: 'Glide',
                                        value: glideScore,
                                        color: const Color(0xFF0EA5E9),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _StatBar(
                                        label: 'Speed',
                                        value: speedScore,
                                        color: const Color(0xFFF59E0B),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _StatBar(
                                        label: 'Agility',
                                        value: agilityScore,
                                        color: const Color(0xFF10B981),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _StatBar(
                                        label: 'Magnet',
                                        value: magnetScore,
                                        color: GameColors.heartRed,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Start ${skin.startingHearts}♥ · Max ${skin.maxHearts}♥ · ${skin.invulnDuration.toStringAsFixed(1)}s Shield',
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                if (!unlocked) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 5,
                                      backgroundColor: const Color(0xFFE2E8F0),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        GameColors.heartRed,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '🔒 $totalHearts/$req ♥ · Collect $remaining more ♥',
                                    style: const TextStyle(
                                      color: Color(0xFF475569),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ] else
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 7,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? GameColors.brandNavy
                                          : GameColors.accentSky,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      selected ? 'Equipped · Fly' : 'Select Bird',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 40,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}

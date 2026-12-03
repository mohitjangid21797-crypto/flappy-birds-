import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'game_config.dart';
import 'game_state.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({
    super.key,
    required this.selectedMap,
    required this.totalHearts,
    this.selectedBird = BirdSkin.skyCap,
  });

  final GameMap selectedMap;
  final int totalHearts;
  final BirdSkin selectedBird;

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  late GameMap _currentSelection;
  String? _lockedHint;
  // -1 = All (100), -2 = Unlocked, 0..9 = specific biome
  int _filterMode = -1;

  @override
  void initState() {
    super.initState();
    _currentSelection = widget.selectedMap;
  }

  List<GameMap> get _filteredMaps {
    if (_filterMode == -1) return GameMap.values;
    if (_filterMode == -2) {
      return GameMap.values
          .where(
            (GameMap m) =>
                HeartProgression.isMapUnlocked(m, widget.totalHearts),
          )
          .toList();
    }
    return GameMap.values
        .where((GameMap m) => m.biomeIndex == _filterMode)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final int totalHearts = widget.totalHearts;
    final int level = HeartProgression.levelFromTotalHearts(totalHearts);
    final String rankTitle = HeartProgression.rankTitleForLevel(level);
    final int intoLevel = HeartProgression.heartsIntoCurrentLevel(totalHearts);
    final int span = HeartProgression.heartsSpanForCurrentLevel(totalHearts);
    final double levelProgress =
        HeartProgression.progressInCurrentLevel(totalHearts);
    final int pillarsPerHeart =
        HeartProgression.pillarsPerHeartForLevel(level);
    final int unlockedCount = GameMap.values
        .where((GameMap m) => HeartProgression.isMapUnlocked(m, totalHearts))
        .length;
    final List<GameMap> visibleMaps = _filteredMaps;

    return Scaffold(
      backgroundColor: const Color(0xFFEEF7FF),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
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
                          onTap: () => Navigator.of(context).pop(_currentSelection),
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
                              'STAGE MAPS (100)',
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
                              '$unlockedCount/${GameMap.values.length} Unlocked · 1 ♥ every $pillarsPerHeart pillars (Lv $level)',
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
                  // Hill Climb-style Rank Progress Strip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: GameColors.panelBorder.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: GameColors.brandNavy,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'LV $level',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  rankTitle,
                                  style: const TextStyle(
                                    color: GameColors.brandNavy,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '$intoLevel/$span ♥ to Lv ${level + 1}',
                              style: const TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: levelProgress,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFE2E8F0),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              GameColors.heartRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Biome Filter Strip (All 100 / Unlocked / 10 Biomes)
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _FilterChipButton(
                          label: 'All (100)',
                          active: _filterMode == -1,
                          onTap: () => setState(() => _filterMode = -1),
                        ),
                        const SizedBox(width: 6),
                        _FilterChipButton(
                          label: 'Unlocked ($unlockedCount)',
                          active: _filterMode == -2,
                          onTap: () => setState(() => _filterMode = -2),
                        ),
                        for (int b = 0; b < GameMap.biomeNames.length; b++) ...[
                          const SizedBox(width: 6),
                          _FilterChipButton(
                            label: '${b + 1}. ${GameMap.biomeNames[b]}',
                            active: _filterMode == b,
                            onTap: () => setState(() => _filterMode = b),
                          ),
                        ],
                      ],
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

            // Maps Grid
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final int crossAxisCount = constraints.maxWidth >= 760
                      ? 3
                      : (constraints.maxWidth >= 460 ? 2 : 1);
                  final double aspectRatio =
                      crossAxisCount == 1 ? 1.40 : 0.88;
                  return GridView.builder(
                    padding: const EdgeInsets.all(14),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: aspectRatio,
                    ),
                    itemCount: visibleMaps.length,
                    itemBuilder: (BuildContext context, int index) {
                      final GameMap map = visibleMaps[index];
                      final bool unlocked =
                          HeartProgression.isMapUnlocked(map, totalHearts);
                      final bool selected =
                          unlocked && map.id == _currentSelection.id;
                      final bool birdMatches =
                          map.recommendedBird == widget.selectedBird;
                      final int req = map.requiredHearts;
                      final int remaining = math.max(0, req - totalHearts);
                      final double unlockProgress = req <= 0
                          ? 1.0
                          : (totalHearts / req).clamp(0.0, 1.0);

                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            if (!unlocked) {
                              setState(() {
                                _lockedHint =
                                    'Need $remaining more ♥ ($totalHearts/$req ♥) to unlock #${map.stageNumber} ${map.label}!';
                              });
                              return;
                            }
                            setState(() {
                              _currentSelection = map;
                              _lockedHint = null;
                            });
                            Navigator.of(context).pop(map);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? GameColors.accentSky
                                    : GameColors.panelBorder
                                        .withValues(alpha: 0.14),
                                width: selected ? 2.0 : 1.2,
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
                                Expanded(
                                  flex: 5,
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(16),
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        CustomPaint(
                                          painter: _MapPreviewPainter(map: map),
                                        ),
                                        Positioned(
                                          top: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: GameColors.brandNavy
                                                  .withValues(alpha: 0.85),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '#${map.stageNumber}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black
                                                  .withValues(alpha: 0.56),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              map.traitLabel,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (!unlocked)
                                          Container(
                                            color: GameColors.brandNavy
                                                .withValues(alpha: 0.45),
                                            alignment: Alignment.center,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: GameColors.brandNavy
                                                    .withValues(alpha: 0.92),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.4),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.lock_rounded,
                                                    color: Colors.white,
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    '$req ♥ Required',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        if (selected)
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: GameColors.accentSky,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'SELECTED',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    8,
                                    12,
                                    10,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              map.label,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: GameColors.brandNavy,
                                                fontSize: 14.5,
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
                                        '${map.biomeName} · ${map.description}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      // Recommended Bird Badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: birdMatches
                                              ? const Color(0xFFDCFCE7)
                                              : const Color(0xFFF1F5F9),
                                          borderRadius:
                                              BorderRadius.circular(7),
                                          border: Border.all(
                                            color: birdMatches
                                                ? const Color(0xFF22C55E)
                                                : const Color(0xFFCBD5E1),
                                          ),
                                        ),
                                        child: Text(
                                          birdMatches
                                              ? '★ Best Match: ${map.recommendedBird.label}'
                                              : 'Best Bird: ${map.recommendedBird.label}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: birdMatches
                                                ? const Color(0xFF15803D)
                                                : const Color(0xFF334155),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      if (!unlocked) ...[
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          child: LinearProgressIndicator(
                                            value: unlockProgress,
                                            minHeight: 5,
                                            backgroundColor:
                                                const Color(0xFFE2E8F0),
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                    Color>(
                                              GameColors.heartRed,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$totalHearts/$req ♥ · Collect $remaining more ♥',
                                          style: const TextStyle(
                                            color: Color(0xFF475569),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ] else
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 6.5,
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: selected
                                                ? GameColors.brandNavy
                                                : GameColors.accentSky,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            selected
                                                ? 'Selected · Play'
                                                : 'Select Map',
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

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? GameColors.brandNavy : const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active
                  ? GameColors.brandNavy
                  : GameColors.panelBorder.withValues(alpha: 0.16),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : GameColors.brandNavy,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPreviewPainter extends CustomPainter {
  const _MapPreviewPainter({required this.map});

  final GameMap map;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect fullRect = Offset.zero & size;
    canvas.drawRect(
      fullRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: map.skyBaseColors,
        ).createShader(fullRect),
    );

    if (map.hasAurora) {
      final Path aurora = Path()
        ..moveTo(0, size.height * 0.26)
        ..quadraticBezierTo(
          size.width * 0.28,
          size.height * 0.12,
          size.width * 0.54,
          size.height * 0.28,
        )
        ..quadraticBezierTo(
          size.width * 0.80,
          size.height * 0.42,
          size.width,
          size.height * 0.18,
        )
        ..lineTo(size.width, size.height * 0.36)
        ..quadraticBezierTo(
          size.width * 0.78,
          size.height * 0.56,
          size.width * 0.52,
          size.height * 0.40,
        )
        ..quadraticBezierTo(
          size.width * 0.25,
          size.height * 0.26,
          0,
          size.height * 0.40,
        )
        ..close();
      canvas.drawPath(
        aurora,
        Paint()..color = map.swatchSecondary.withValues(alpha: 0.28),
      );
    }

    if (map.hasRainbow) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width * 0.52, size.height * 0.84),
          radius: size.width * 0.40,
        ),
        math.pi * 1.08,
        math.pi * 0.84,
        false,
        Paint()
          ..color = const Color(0x44FDE047)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0,
      );
    }

    final double cx = size.width * map.celestialX;
    final double cy = size.height * (0.14 + 0.54 * map.celestialY);
    final double cr = 13.0 * map.celestialScale;
    final Offset cPos = Offset(cx, cy);
    if (map.celestialTheme == CelestialTheme.volcanicEclipse) {
      canvas.drawCircle(
        cPos,
        cr * 1.15,
        Paint()..color = const Color(0x72FB923C),
      );
      canvas.drawCircle(
        cPos,
        cr * 0.85,
        Paint()..color = const Color(0xFF1C0A12),
      );
      canvas.drawCircle(
        cPos,
        cr * 0.85,
        Paint()
          ..color = const Color(0xFFFDBA74)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    } else if (map.celestialTheme == CelestialTheme.auroraNight) {
      final Path full = Path()..addOval(Rect.fromCircle(center: cPos, radius: cr));
      final Path cut = Path()
        ..addOval(
          Rect.fromCircle(
            center: cPos + Offset(cr * 0.42, -cr * 0.2),
            radius: cr * 0.82,
          ),
        );
      canvas.drawPath(
        Path.combine(PathOperation.difference, full, cut),
        Paint()..color = const Color(0xFFEEF2FF),
      );
    } else {
      canvas.drawCircle(
        cPos,
        cr * 1.45,
        Paint()..color = map.swatchSecondary.withValues(alpha: 0.28),
      );
      canvas.drawCircle(cPos, cr, Paint()..color = map.cloudFill);
    }

    if (map.hasRingedPlanet) {
      final Offset pPos = Offset(size.width - cx * 0.65, size.height * 0.22);
      canvas.drawCircle(
        pPos,
        9.0,
        Paint()..color = map.swatchSecondary.withValues(alpha: 0.85),
      );
      canvas.drawOval(
        Rect.fromCenter(center: pPos, width: 32, height: 8),
        Paint()
          ..color = const Color(0xB2FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    final Path backHill = _buildBackTerrainPath(size);
    canvas.drawPath(backHill, Paint()..color = map.hillBack);

    if (map.terrainStyle == TerrainStyle.floatingIslands) {
      final Paint islandPaint = Paint()..color = map.hillBack;
      canvas.drawPath(
        Path()
          ..moveTo(size.width * 0.09, size.height * 0.36)
          ..lineTo(size.width * 0.32, size.height * 0.36)
          ..lineTo(size.width * 0.27, size.height * 0.48)
          ..lineTo(size.width * 0.14, size.height * 0.46)
          ..close(),
        islandPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(size.width * 0.52, size.height * 0.28)
          ..lineTo(size.width * 0.77, size.height * 0.28)
          ..lineTo(size.width * 0.71, size.height * 0.42)
          ..lineTo(size.width * 0.58, size.height * 0.40)
          ..close(),
        islandPaint,
      );
    }

    final Path frontHill = _buildFrontTerrainPath(size);
    canvas.drawPath(frontHill, Paint()..color = map.hillFront);

    if (map.atmosphereKind == AtmosphereKind.rainShowers ||
        map.atmosphereKind == AtmosphereKind.neonDataRain) {
      final Paint streakPaint = Paint()
        ..color = const Color(0x8CFFFFFF)
        ..strokeWidth = 1.4;
      for (final double rx in <double>[0.18, 0.39, 0.64, 0.88]) {
        final double x = size.width * rx;
        canvas.drawLine(
          Offset(x, size.height * 0.16),
          Offset(x - 6, size.height * 0.30),
          streakPaint,
        );
      }
    } else if (map.atmosphereKind == AtmosphereKind.snowfall ||
        map.atmosphereKind == AtmosphereKind.abyssBubbles ||
        map.atmosphereKind == AtmosphereKind.volcanicEmbers ||
        map.atmosphereKind == AtmosphereKind.fireflies) {
      final Color dotColor =
          map.atmosphereKind == AtmosphereKind.volcanicEmbers
              ? const Color(0xCCFB923C)
              : (map.atmosphereKind == AtmosphereKind.fireflies
                  ? const Color(0xCCFDE047)
                  : const Color(0xCCFFFFFF));
      final Paint dotPaint = Paint()..color = dotColor;
      canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.28), 2.2, dotPaint);
      canvas.drawCircle(Offset(size.width * 0.37, size.height * 0.42), 1.8, dotPaint);
      canvas.drawCircle(Offset(size.width * 0.55, size.height * 0.22), 2.5, dotPaint);
      canvas.drawCircle(Offset(size.width * 0.84, size.height * 0.38), 2.0, dotPaint);
    }

    final double px = size.width * 0.68;
    const double pw = 24;
    final ObstacleKind leadObstacle =
        map.obstacleMix.isNotEmpty ? map.obstacleMix.first : ObstacleKind.emeraldCylinder;
    if (leadObstacle == ObstacleKind.crystalSpire) {
      final Paint crystalPaint = Paint()..color = map.primaryPillarGradient[1];
      canvas.drawPath(
        Path()
          ..moveTo(px, 0)
          ..lineTo(px + pw, 0)
          ..lineTo(px + pw, size.height * 0.26)
          ..lineTo(px + pw * 0.5, size.height * 0.40)
          ..lineTo(px, size.height * 0.26)
          ..close(),
        crystalPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(px, size.height * 0.82)
          ..lineTo(px + pw, size.height * 0.82)
          ..lineTo(px + pw, size.height * 0.66)
          ..lineTo(px + pw * 0.5, size.height * 0.54)
          ..lineTo(px, size.height * 0.66)
          ..close(),
        crystalPaint,
      );
    } else if (leadObstacle == ObstacleKind.skyDrone) {
      final Offset dCenter = Offset(px + pw * 0.5, size.height * 0.45);
      canvas.drawCircle(dCenter, 13.0, Paint()..color = const Color(0xFF4338CA));
      canvas.drawCircle(dCenter, 5.0, Paint()..color = const Color(0xFFFB7185));
    } else {
      final Rect topPipe = Rect.fromLTWH(px, 0, pw, size.height * 0.34);
      final Rect botPipe = Rect.fromLTWH(
        px,
        size.height * 0.62,
        pw,
        size.height * 0.22,
      );
      final Paint pipePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: map.primaryPillarGradient,
        ).createShader(topPipe);
      canvas.drawRect(topPipe, pipePaint);
      canvas.drawRect(botPipe, pipePaint);
    }

    final double groundTop = size.height * 0.82;
    canvas.drawRect(
      Rect.fromLTWH(0, groundTop, size.width, 6),
      Paint()..color = map.grassBright,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, groundTop + 6, size.width, size.height - groundTop - 6),
      Paint()..color = map.soilMid,
    );
  }

  Path _buildBackTerrainPath(Size size) {
    final double w = size.width;
    final double h = size.height;
    switch (map.terrainStyle) {
      case TerrainStyle.alpinePeaks:
        return Path()
          ..moveTo(0, h * 0.82)
          ..lineTo(w * 0.14, h * 0.36)
          ..lineTo(w * 0.28, h * 0.68)
          ..lineTo(w * 0.44, h * 0.26)
          ..lineTo(w * 0.60, h * 0.66)
          ..lineTo(w * 0.76, h * 0.32)
          ..lineTo(w * 0.90, h * 0.66)
          ..lineTo(w, h * 0.42)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
      case TerrainStyle.canyonMesas:
        return Path()
          ..moveTo(0, h * 0.82)
          ..lineTo(w * 0.08, h * 0.82)
          ..lineTo(w * 0.12, h * 0.44)
          ..lineTo(w * 0.30, h * 0.44)
          ..lineTo(w * 0.34, h * 0.74)
          ..lineTo(w * 0.48, h * 0.74)
          ..lineTo(w * 0.52, h * 0.38)
          ..lineTo(w * 0.74, h * 0.38)
          ..lineTo(w * 0.78, h * 0.72)
          ..lineTo(w * 0.90, h * 0.48)
          ..lineTo(w, h * 0.48)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
      case TerrainStyle.cyberSkyline:
        return Path()
          ..moveTo(0, h * 0.82)
          ..lineTo(0, h * 0.48)
          ..lineTo(w * 0.12, h * 0.48)
          ..lineTo(w * 0.12, h * 0.64)
          ..lineTo(w * 0.18, h * 0.64)
          ..lineTo(w * 0.18, h * 0.32)
          ..lineTo(w * 0.32, h * 0.32)
          ..lineTo(w * 0.32, h * 0.58)
          ..lineTo(w * 0.44, h * 0.58)
          ..lineTo(w * 0.44, h * 0.40)
          ..lineTo(w * 0.58, h * 0.40)
          ..lineTo(w * 0.58, h * 0.66)
          ..lineTo(w * 0.66, h * 0.66)
          ..lineTo(w * 0.66, h * 0.30)
          ..lineTo(w * 0.82, h * 0.30)
          ..lineTo(w * 0.82, h * 0.62)
          ..lineTo(w, h * 0.62)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
      case TerrainStyle.pyramidMonoliths:
        return Path()
          ..moveTo(0, h * 0.82)
          ..lineTo(w * 0.08, h * 0.82)
          ..lineTo(w * 0.24, h * 0.38)
          ..lineTo(w * 0.40, h * 0.82)
          ..lineTo(w * 0.48, h * 0.82)
          ..lineTo(w * 0.64, h * 0.32)
          ..lineTo(w * 0.82, h * 0.82)
          ..lineTo(w, h * 0.58)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
      default:
        return Path()
          ..moveTo(0, h * 0.72)
          ..quadraticBezierTo(w * 0.28, h * 0.50, w * 0.58, h * 0.68)
          ..quadraticBezierTo(w * 0.82, h * 0.52, w, h * 0.66)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
    }
  }

  Path _buildFrontTerrainPath(Size size) {
    final double w = size.width;
    final double h = size.height;
    switch (map.terrainStyle) {
      case TerrainStyle.alpinePeaks:
        return Path()
          ..moveTo(0, h * 0.84)
          ..lineTo(w * 0.18, h * 0.58)
          ..lineTo(w * 0.36, h * 0.80)
          ..lineTo(w * 0.54, h * 0.54)
          ..lineTo(w * 0.72, h * 0.80)
          ..lineTo(w * 0.88, h * 0.56)
          ..lineTo(w, h * 0.74)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
      case TerrainStyle.cyberSkyline:
        return Path()
          ..moveTo(0, h * 0.84)
          ..lineTo(w * 0.08, h * 0.84)
          ..lineTo(w * 0.08, h * 0.60)
          ..lineTo(w * 0.22, h * 0.60)
          ..lineTo(w * 0.22, h * 0.76)
          ..lineTo(w * 0.34, h * 0.76)
          ..lineTo(w * 0.34, h * 0.54)
          ..lineTo(w * 0.50, h * 0.54)
          ..lineTo(w * 0.50, h * 0.76)
          ..lineTo(w * 0.68, h * 0.76)
          ..lineTo(w * 0.68, h * 0.58)
          ..lineTo(w * 0.84, h * 0.58)
          ..lineTo(w * 0.84, h * 0.78)
          ..lineTo(w, h * 0.78)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
      default:
        return Path()
          ..moveTo(0, h * 0.80)
          ..quadraticBezierTo(w * 0.35, h * 0.65, w * 0.70, h * 0.78)
          ..quadraticBezierTo(w * 0.88, h * 0.70, w, h * 0.78)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
    }
  }

  @override
  bool shouldRepaint(covariant _MapPreviewPainter oldDelegate) =>
      oldDelegate.map.id != map.id;
}

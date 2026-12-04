import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'bird_shop.dart';
import 'game_config.dart';
import 'game_state.dart';
import 'pixel_sprites.dart';

class BirdsScreenResult {
  const BirdsScreenResult({
    required this.selectedBird,
    required this.selectedPremiumSkin,
    required this.spentHearts,
    required this.purchasedBirds,
    required this.birdUpgrades,
  });

  final BirdSkin selectedBird;
  final PremiumBirdSkin? selectedPremiumSkin;
  final int spentHearts;
  final List<String> purchasedBirds;
  final Map<String, int> birdUpgrades;
}

enum _BirdsTab { all, shop, garage }

class BirdsScreen extends StatefulWidget {
  const BirdsScreen({
    super.key,
    required this.selectedBird,
    required this.selectedMap,
    required this.totalHearts,
    this.selectedPremiumSkin,
    this.spentHearts = 0,
    this.purchasedBirds = const <String>[],
    this.birdUpgrades = const <String, int>{},
  });

  final BirdSkin selectedBird;
  final PremiumBirdSkin? selectedPremiumSkin;
  final GameMap selectedMap;
  final int totalHearts;
  final int spentHearts;
  final List<String> purchasedBirds;
  final Map<String, int> birdUpgrades;

  @override
  State<BirdsScreen> createState() => _BirdsScreenState();
}

class _BirdsScreenState extends State<BirdsScreen> {
  late BirdSkin _currentSelection;
  PremiumBirdSkin? _currentPremiumSkin;
  late int _spentHearts;
  late List<String> _purchasedBirds;
  late Map<String, int> _birdUpgrades;
  _BirdsTab _activeTab = _BirdsTab.all;
  String? _lockedHint;
  String? _shopFeedback;

  @override
  void initState() {
    super.initState();
    _currentSelection = widget.selectedBird;
    _currentPremiumSkin = widget.selectedPremiumSkin;
    _spentHearts = widget.spentHearts;
    _purchasedBirds = List<String>.from(widget.purchasedBirds);
    _birdUpgrades = Map<String, int>.from(widget.birdUpgrades);
  }

  BirdsScreenResult _buildResult() => BirdsScreenResult(
        selectedBird: _currentSelection,
        selectedPremiumSkin: _currentPremiumSkin,
        spentHearts: _spentHearts,
        purchasedBirds: List<String>.from(_purchasedBirds),
        birdUpgrades: Map<String, int>.from(_birdUpgrades),
      );

  void _handlePurchasePremium(PremiumBirdSkin skin, int price) {
    final int available =
        HeartProgression.availableHearts(widget.totalHearts, _spentHearts);
    if (available < price) {
      final int deficit = price - available;
      setState(() {
        _lockedHint =
            'Need $deficit more ♥ in your wallet ($available/$price ♥) to unlock ${skin.label}.';
      });
      return;
    }
    setState(() {
      if (!_purchasedBirds.contains(skin.name)) {
        _purchasedBirds.add(skin.name);
        _spentHearts += price;
      }
      _currentPremiumSkin = skin;
      _lockedHint = null;
      _shopFeedback = 'Unlocked & Equipped ${skin.label} for $price ♥!';
    });
  }

  void _handlePurchaseGarageBird(BirdSkin bird, int price) {
    final int available =
        HeartProgression.availableHearts(widget.totalHearts, _spentHearts);
    if (available < price) {
      final int deficit = price - available;
      setState(() {
        _lockedHint =
            'Need $deficit more ♥ to buy ${bird.label} early ($available/$price ♥) or earn ${math.max(0, bird.unlockHearts - widget.totalHearts)} more lifetime ♥.';
      });
      return;
    }
    setState(() {
      if (!_purchasedBirds.contains(bird.name)) {
        _purchasedBirds.add(bird.name);
        _spentHearts += price;
      }
      _currentSelection = bird;
      _currentPremiumSkin = null;
      _lockedHint = null;
      _shopFeedback = 'Bought & Equipped ${bird.label} for $price ♥!';
    });
  }

  void _handleUpgradeBird(String birdId, String label, int cost) {
    final int currentLv = HeartProgression.birdUpgradeLevelFor(
      birdId,
      _birdUpgrades,
    );
    if (currentLv >= HeartProgression.maxBirdUpgradeLevel) return;
    final int available =
        HeartProgression.availableHearts(widget.totalHearts, _spentHearts);
    if (available < cost) {
      final int deficit = cost - available;
      setState(() {
        _lockedHint =
            'Need $deficit more ♥ to upgrade $label to Lv ${currentLv + 1} ($available/$cost ♥).';
      });
      return;
    }
    setState(() {
      _spentHearts += cost;
      _birdUpgrades[birdId] = currentLv + 1;
      _lockedHint = null;
      _shopFeedback =
          'Upgraded $label to Lv ${currentLv + 1} for $cost ♥! Capability boosted.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final int totalHearts = widget.totalHearts;
    final int availableHearts =
        HeartProgression.availableHearts(totalHearts, _spentHearts);
    final int unlockedCount = BirdSkin.values
        .where((BirdSkin s) => HeartProgression.isBirdUnlocked(
              s,
              totalHearts,
              purchasedIds: _purchasedBirds,
            ))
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
                              Navigator.of(context).pop(_buildResult()),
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
                              '$unlockedCount/${BirdSkin.values.length} Garage · ${PremiumBirdSkin.values.length} Shop Skins · Spend ♥ without losing Level',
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '♥ $availableHearts',
                            style: const TextStyle(
                              color: GameColors.heartRed,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Total $totalHearts ♥',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Map #${widget.selectedMap.stageNumber} ${widget.selectedMap.label} (${widget.selectedMap.biomeName}) · Best Match: ${recommended.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF166534),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: GameColors.panelBorder.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(_BirdsTab.all, 'All'),
                        const SizedBox(width: 4),
                        _buildTabButton(_BirdsTab.shop, 'Bird Shop'),
                        const SizedBox(width: 4),
                        _buildTabButton(_BirdsTab.garage, 'Garage'),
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

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeartMasteryBanner(totalHearts),
                    const SizedBox(height: 14),
                    if (_activeTab == _BirdsTab.all ||
                        _activeTab == _BirdsTab.shop) ...[
                      BirdShop(
                        totalHearts: totalHearts,
                        spentHearts: _spentHearts,
                        purchasedBirds: _purchasedBirds,
                        selectedPremiumSkin: _currentPremiumSkin,
                        shopFeedback: _shopFeedback,
                        birdUpgrades: _birdUpgrades,
                        onPurchasePremiumSkin: _handlePurchasePremium,
                        onUpgradePremiumSkin: (PremiumBirdSkin skin, int cost) =>
                            _handleUpgradeBird(skin.name, skin.label, cost),
                        onSelectPremiumSkin: (PremiumBirdSkin skin) {
                          setState(() {
                            _currentPremiumSkin = skin;
                            _lockedHint = null;
                          });
                          Navigator.of(context).pop(_buildResult());
                        },
                      ),
                      if (_activeTab == _BirdsTab.all)
                        const SizedBox(height: 20),
                    ],
                    if (_activeTab == _BirdsTab.all ||
                        _activeTab == _BirdsTab.garage) ...[
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'BIOME FLEET',
                            style: TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Text(
                            'Earn lifetime ♥ or buy early',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LayoutBuilder(
                        builder: (
                          BuildContext context,
                          BoxConstraints constraints,
                        ) {
                          final bool twoCol = constraints.maxWidth >= 680;
                          final List<Widget> cards = BirdSkin.values
                              .map((BirdSkin skin) => _buildGarageCard(
                                    skin: skin,
                                    totalHearts: totalHearts,
                                    availableHearts: availableHearts,
                                  ))
                              .toList();

                          if (!twoCol) {
                            return Column(
                              children: [
                                for (int i = 0; i < cards.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 12),
                                  cards[i],
                                ],
                              ],
                            );
                          }

                          final List<Widget> rows = <Widget>[];
                          for (int i = 0; i < cards.length; i += 2) {
                            rows.add(
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: cards[i]),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: i + 1 < cards.length
                                        ? cards[i + 1]
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            );
                            if (i + 2 < cards.length) {
                              rows.add(const SizedBox(height: 14));
                            }
                          }
                          return Column(children: rows);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(_BirdsTab tab, String label) {
    final bool active = _activeTab == tab;
    return Expanded(
      child: Material(
        color: active ? GameColors.brandNavy : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => setState(() => _activeTab = tab),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? Colors.white : GameColors.brandNavy,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeartMasteryBanner(int totalHearts) {
    final int tier = HeartProgression.heartMasteryTier(totalHearts);
    final int? nextThreshold =
        HeartProgression.nextHeartMasteryThreshold(totalHearts);
    final double progress = nextThreshold == null
        ? 1.0
        : (totalHearts / nextThreshold).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: GameColors.heartRed.withValues(alpha: 0.25),
          width: 1.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F2744),
            blurRadius: 12,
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: GameColors.heartRed,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'HEART MASTERY TIER $tier/5',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  nextThreshold != null
                      ? 'Next Tier at $nextThreshold ♥ ($totalHearts/$nextThreshold ♥)'
                      : 'Max Lifetime Heart Mastery Active ($totalHearts ♥)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            tier == 0
                ? 'Collect 10 ♥ or spend wallet ♥ below to boost Glide, Speed, Agility, Magnet & Max Shields against 2♥ ⚡/● hazards!'
                : 'Active Bonus to ALL Birds: +${(tier * 0.08).toStringAsFixed(2)}s Shield · +${tier * 5}% Magnet · -${(tier * 1.5).toStringAsFixed(1)}% Hitbox${tier >= 3 ? ' · +1 Max ♥' : ''}${tier >= 4 ? ' · +1 Start ♥' : ''}',
            style: const TextStyle(
              color: GameColors.brandNavy,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                GameColors.heartRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGarageCard({
    required BirdSkin skin,
    required int totalHearts,
    required int availableHearts,
  }) {
    final bool unlocked = HeartProgression.isBirdUnlocked(
      skin,
      totalHearts,
      purchasedIds: _purchasedBirds,
    );
    final int upgradeLevel =
        HeartProgression.birdUpgradeLevelFor(skin.name, _birdUpgrades);
    final ActiveBirdProfile resolved = ActiveBirdProfile.resolve(
      skin,
      null,
      totalHearts,
      upgradeLevel,
    );
    final int upgradeCost = HeartProgression.birdUpgradeCost(upgradeLevel);
    final bool isMaxUpgrade =
        upgradeLevel >= HeartProgression.maxBirdUpgradeLevel;
    final bool canUpgrade =
        unlocked && !isMaxUpgrade && availableHearts >= upgradeCost;

    final bool selected =
        unlocked && _currentPremiumSkin == null && skin == _currentSelection;
    final bool isMapBest = skin == widget.selectedMap.recommendedBird;
    final int req = skin.unlockHearts;
    final int remaining = math.max(0, req - totalHearts);
    final bool canBuyEarly =
        !unlocked && skin.shopPrice > 0 && availableHearts >= skin.shopPrice;
    final double progress =
        req <= 0 ? 1.0 : (totalHearts / req).clamp(0.0, 1.0);

    final double glideScore =
        ((1.15 - resolved.gravityScale) / 0.45).clamp(0.25, 1.0);
    final double speedScore =
        ((resolved.speedScale - 0.85) / 0.40).clamp(0.25, 1.0);
    final double agilityScore =
        ((1.05 - resolved.hitRadiusScale) / 0.32).clamp(0.25, 1.0);
    final double magnetScore =
        ((resolved.heartMagnetScale - 0.85) / 1.10).clamp(0.25, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected
              ? GameColors.accentSky
              : (isMapBest
                  ? const Color(0xFF22C55E)
                  : GameColors.panelBorder.withValues(alpha: 0.14)),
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
                  color: skin.accentGlow.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: skin.primaryMid.withValues(alpha: 0.35),
                  ),
                ),
                child: CustomPaint(
                  painter: BirdPreviewPainter(skin: skin),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            skin.label,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          req == 0
                              ? (upgradeLevel > 0
                                  ? 'Starter · Lv$upgradeLevel'
                                  : 'Starter')
                              : (unlocked
                                  ? (upgradeLevel > 0
                                      ? 'Unlocked · Lv$upgradeLevel'
                                      : 'Unlocked')
                                  : '$req ♥'),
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
                    if (isMapBest) ...[
                      const SizedBox(height: 2),
                      Text(
                        '★ Best Match for ${widget.selectedMap.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF15803D),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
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
          const SizedBox(height: 8),
          Text(
            'Start ${resolved.startingHearts}♥ · Max ${resolved.maxHearts}♥ · ${resolved.invulnDuration.toStringAsFixed(2)}s Shield${upgradeLevel > 0 ? ' · Up Lv$upgradeLevel/5' : ''}',
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (!unlocked) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  GameColors.heartRed,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$totalHearts/$req ♥ · $remaining more ♥',
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (skin.shopPrice > 0)
                  Material(
                    color: canBuyEarly
                        ? GameColors.heartRed
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () =>
                          _handlePurchaseGarageBird(skin, skin.shopPrice),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: canBuyEarly
                              ? null
                              : Border.all(
                                  color: GameColors.panelBorder
                                      .withValues(alpha: 0.14),
                                ),
                        ),
                        child: Text(
                          'Buy Early · ${skin.shopPrice} ♥',
                          style: TextStyle(
                            color: canBuyEarly
                                ? Colors.white
                                : const Color(0xFF64748B),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: selected ? GameColors.brandNavy : GameColors.accentSky,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _currentSelection = skin;
                          _currentPremiumSkin = null;
                          _lockedHint = null;
                        });
                        Navigator.of(context).pop(_buildResult());
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          selected ? 'Equipped · Fly' : 'Select Bird',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: isMaxUpgrade
                      ? const Color(0xFFECFDF5)
                      : (canUpgrade
                          ? GameColors.heartRed
                          : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: isMaxUpgrade
                        ? null
                        : () =>
                            _handleUpgradeBird(skin.name, skin.label, upgradeCost),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: isMaxUpgrade
                            ? Border.all(color: const Color(0xFF10B981))
                            : (canUpgrade
                                ? null
                                : Border.all(
                                    color: GameColors.panelBorder
                                        .withValues(alpha: 0.14),
                                  )),
                      ),
                      child: Text(
                        isMaxUpgrade ? 'MAX Lv5' : 'Up +1 · $upgradeCost ♥',
                        style: TextStyle(
                          color: isMaxUpgrade
                              ? const Color(0xFF15803D)
                              : (canUpgrade
                                  ? Colors.white
                                  : const Color(0xFF64748B)),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                        ),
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

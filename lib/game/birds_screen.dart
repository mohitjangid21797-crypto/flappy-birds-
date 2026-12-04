import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'bird_shop.dart';
import 'diamond_icon.dart';
import 'game_config.dart';
import 'game_state.dart';
import 'pixel_sprites.dart';
import 'sfx.dart';

class BirdsScreenResult {
  const BirdsScreenResult({
    required this.selectedBird,
    required this.selectedPremiumSkin,
    required this.diamonds,
    required this.purchasedBirds,
    required this.birdUpgrades,
  });

  final BirdSkin selectedBird;
  final PremiumBirdSkin? selectedPremiumSkin;
  final int diamonds;
  final List<String> purchasedBirds;
  final Map<String, int> birdUpgrades;
}

enum _BirdsTab { all, shop, garage }

class BirdsScreen extends StatefulWidget {
  const BirdsScreen({
    super.key,
    required this.selectedBird,
    required this.selectedMap,
    required this.diamonds,
    required this.totalHearts,
    this.selectedPremiumSkin,
    this.purchasedBirds = const <String>[],
    this.birdUpgrades = const <String, int>{},
    this.sfx,
  });

  final BirdSkin selectedBird;
  final PremiumBirdSkin? selectedPremiumSkin;
  final GameMap selectedMap;
  final int diamonds;
  final int totalHearts;
  final List<String> purchasedBirds;
  final Map<String, int> birdUpgrades;
  final SoundController? sfx;

  @override
  State<BirdsScreen> createState() => _BirdsScreenState();
}

class _BirdsScreenState extends State<BirdsScreen> {
  late BirdSkin _currentSelection;
  PremiumBirdSkin? _currentPremiumSkin;
  late int _diamonds;
  late List<String> _purchasedBirds;
  late Map<String, int> _birdUpgrades;
  _BirdsTab _activeTab = _BirdsTab.all;
  BirdRarity? _rarityFilter;
  String? _lockedHint;
  String? _shopFeedback;
  bool _isPurchasing = false;
  String? _justUnlockedId;

  @override
  void initState() {
    super.initState();
    _currentSelection = widget.selectedBird;
    _currentPremiumSkin = widget.selectedPremiumSkin;
    _diamonds = widget.diamonds;
    _purchasedBirds = List<String>.from(widget.purchasedBirds);
    _birdUpgrades = Map<String, int>.from(widget.birdUpgrades);
  }

  BirdsScreenResult _buildResult() => BirdsScreenResult(
        selectedBird: _currentSelection,
        selectedPremiumSkin: _currentPremiumSkin,
        diamonds: _diamonds,
        purchasedBirds: List<String>.from(_purchasedBirds),
        birdUpgrades: Map<String, int>.from(_birdUpgrades),
      );

  void _triggerUnlockHighlight(String id) {
    setState(() {
      _justUnlockedId = id;
    });
    Future<void>.delayed(const Duration(milliseconds: 950), () {
      if (mounted && _justUnlockedId == id) {
        setState(() {
          _justUnlockedId = null;
        });
      }
    });
  }

  void _handlePurchasePremium(PremiumBirdSkin skin) {
    if (HeartProgression.isPremiumSkinUnlocked(skin, _purchasedBirds)) {
      setState(() {
        _currentPremiumSkin = skin;
        _lockedHint = null;
      });
      Navigator.of(context).pop(_buildResult());
      return;
    }
    if (_isPurchasing) return;
    _isPurchasing = true;
    final DiamondPurchaseResult<String> res =
        HeartProgression.unlockBirdWithDiamonds(
      skin.name,
      skin.diamondPrice,
      _diamonds,
      _purchasedBirds,
    );
    if (!res.ok) {
      _isPurchasing = false;
      final int deficit = math.max(0, skin.diamondPrice - _diamonds);
      setState(() {
        _lockedHint =
            'Insufficient Diamonds: need $deficit more Diamonds ($_diamonds/${skin.diamondPrice}) to unlock ${skin.label}.';
      });
      return;
    }
    widget.sfx?.play(GameSfx.birdUnlock);
    setState(() {
      _diamonds = res.diamonds;
      _purchasedBirds = res.unlockedIds;
      _currentPremiumSkin = skin;
      _lockedHint = null;
      _shopFeedback =
          'Bird Unlocked! ${skin.label} (${skin.rarity.label}) equipped for ${skin.diamondPrice} Diamonds.';
    });
    _isPurchasing = false;
    _triggerUnlockHighlight(skin.name);
  }

  void _handlePurchaseGarageBird(BirdSkin bird) {
    if (HeartProgression.isBirdUnlocked(bird, purchasedIds: _purchasedBirds)) {
      setState(() {
        _currentSelection = bird;
        _currentPremiumSkin = null;
        _lockedHint = null;
      });
      Navigator.of(context).pop(_buildResult());
      return;
    }
    if (_isPurchasing) return;
    _isPurchasing = true;
    final DiamondPurchaseResult<String> res =
        HeartProgression.unlockBirdWithDiamonds(
      bird.name,
      bird.diamondPrice,
      _diamonds,
      _purchasedBirds,
    );
    if (!res.ok) {
      _isPurchasing = false;
      final int deficit = math.max(0, bird.diamondPrice - _diamonds);
      setState(() {
        _lockedHint =
            'Insufficient Diamonds: need $deficit more Diamonds ($_diamonds/${bird.diamondPrice}) to unlock ${bird.label}.';
      });
      return;
    }
    widget.sfx?.play(GameSfx.birdUnlock);
    setState(() {
      _diamonds = res.diamonds;
      _purchasedBirds = res.unlockedIds;
      _currentSelection = bird;
      _currentPremiumSkin = null;
      _lockedHint = null;
      _shopFeedback =
          'Bird Unlocked! ${bird.label} (${bird.rarity.label}) equipped for ${bird.diamondPrice} Diamonds.';
    });
    _isPurchasing = false;
    _triggerUnlockHighlight(bird.name);
  }

  void _handleUpgradeBird(String birdId, String label) {
    final int currentLv = HeartProgression.birdUpgradeLevelFor(
      birdId,
      _birdUpgrades,
    );
    if (currentLv >= HeartProgression.maxBirdUpgradeLevel) return;
    final int cost = HeartProgression.birdUpgradeCost(currentLv);
    final BirdUpgradeResult res = HeartProgression.upgradeBirdWithDiamonds(
      birdId,
      _diamonds,
      _birdUpgrades,
    );
    if (!res.ok) {
      final int deficit = math.max(0, cost - _diamonds);
      setState(() {
        _lockedHint =
            'Need $deficit more Diamonds to upgrade $label to Lv ${currentLv + 1} ($_diamonds/$cost).';
      });
      return;
    }
    widget.sfx?.play(GameSfx.milestone);
    setState(() {
      _diamonds = res.diamonds;
      _birdUpgrades = res.upgrades;
      _lockedHint = null;
      _shopFeedback =
          'Upgraded $label to Lv ${res.newLevel} for $cost Diamonds! Capability boosted.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final int totalHearts = widget.totalHearts;
    final int unlockedGarageCount = BirdSkin.values
        .where((BirdSkin s) => HeartProgression.isBirdUnlocked(
              s,
              purchasedIds: _purchasedBirds,
            ))
        .length;
    final int unlockedShopCount = PremiumBirdSkin.values
        .where((PremiumBirdSkin s) =>
            HeartProgression.isPremiumSkinUnlocked(s, _purchasedBirds))
        .length;
    final List<BirdSkin> visibleGarageBirds = BirdSkin.values
        .where((BirdSkin s) => _rarityFilter == null || s.rarity == _rarityFilter)
        .toList();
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
                              'BIRD UNLOCKING & GARAGE',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: GameColors.brandNavy,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              '${unlockedGarageCount + unlockedShopCount}/${BirdSkin.values.length + PremiumBirdSkin.values.length} Unlocked · Common · Rare · Epic · Legendary',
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
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF0284C7).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const DiamondIcon(size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '$_diamonds',
                              style: const TextStyle(
                                color: Color(0xFF0369A1),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Map #${widget.selectedMap.stageNumber} ${widget.selectedMap.label} · Best Match: ${recommended.label}',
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
                        _buildTabButton(_BirdsTab.all, 'All Birds'),
                        const SizedBox(width: 4),
                        _buildTabButton(_BirdsTab.shop, 'Elite Shop'),
                        const SizedBox(width: 4),
                        _buildTabButton(_BirdsTab.garage, 'Fleet'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildRarityChip(
                          label: 'All Rarities',
                          selected: _rarityFilter == null,
                          color: GameColors.brandNavy,
                          bgColor: const Color(0xFFF1F5F9),
                          borderColor: GameColors.panelBorder.withValues(alpha: 0.14),
                          onTap: () => setState(() => _rarityFilter = null),
                        ),
                        for (final BirdRarity r in BirdRarity.values) ...[
                          const SizedBox(width: 6),
                          _buildRarityChip(
                            label: r.label,
                            selected: _rarityFilter == r,
                            color: r.color,
                            bgColor: r.bgColor,
                            borderColor: r.borderColor,
                            onTap: () => setState(() => _rarityFilter = r),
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
                        diamonds: _diamonds,
                        totalHearts: totalHearts,
                        purchasedBirds: _purchasedBirds,
                        selectedPremiumSkin: _currentPremiumSkin,
                        shopFeedback: _shopFeedback,
                        rarityFilter: _rarityFilter,
                        birdUpgrades: _birdUpgrades,
                        justUnlockedId: _justUnlockedId,
                        onPurchasePremiumSkin: _handlePurchasePremium,
                        onUpgradePremiumSkin: (PremiumBirdSkin skin) =>
                            _handleUpgradeBird(skin.name, skin.label),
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
                    if ((_activeTab == _BirdsTab.all ||
                            _activeTab == _BirdsTab.garage) &&
                        visibleGarageBirds.isNotEmpty) ...[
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
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Unlock permanently with ',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              DiamondIcon(size: 11),
                              SizedBox(width: 3),
                              Text(
                                'Diamonds',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
                          final List<Widget> cards = visibleGarageBirds
                              .map((BirdSkin skin) => _buildGarageCard(
                                    skin: skin,
                                    totalHearts: totalHearts,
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

  Widget _buildRarityChip({
    required String label,
    required bool selected,
    required Color color,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? color : bgColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? color : borderColor),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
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
                  'LIFELINE MASTERY TIER $tier/5',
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
                      ? 'Next Milestone at $nextThreshold ♥ ($totalHearts/$nextThreshold ♥)'
                      : 'Max Lifeline Mastery Active ($totalHearts ♥)',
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
                ? 'Hearts are lifelines only (never spent). Earn lifeline ♥ milestones for passive Glide & Shield boosts, and spend Diamonds below to unlock or upgrade birds!'
                : 'Passive Lifeline Bonus: +${(tier * 0.08).toStringAsFixed(2)}s Shield · +${tier * 5}% Magnet · -${(tier * 1.5).toStringAsFixed(1)}% Hitbox${tier >= 3 ? ' · +1 Max ♥' : ''}${tier >= 4 ? ' · +1 Start ♥' : ''}',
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
  }) {
    final bool unlocked = HeartProgression.isBirdUnlocked(
      skin,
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
        unlocked && !isMaxUpgrade && _diamonds >= upgradeCost;

    final bool selected =
        unlocked && _currentPremiumSkin == null && skin == _currentSelection;
    final bool isMapBest = skin == widget.selectedMap.recommendedBird;
    final int price = skin.diamondPrice;
    final bool canAfford = _diamonds >= price;
    final int deficit = math.max(0, price - _diamonds);
    final double progress =
        price <= 0 ? 1.0 : (_diamonds / price).clamp(0.0, 1.0);

    final double glideScore =
        ((1.15 - resolved.gravityScale) / 0.45).clamp(0.25, 1.0);
    final double speedScore =
        ((resolved.speedScale - 0.85) / 0.40).clamp(0.25, 1.0);
    final double agilityScore =
        ((1.05 - resolved.hitRadiusScale) / 0.32).clamp(0.25, 1.0);
    final double magnetScore =
        ((resolved.heartMagnetScale - 0.85) / 1.10).clamp(0.25, 1.0);

    final bool isJustUnlocked = _justUnlockedId == skin.name;

    return AnimatedScale(
      scale: isJustUnlocked ? 1.03 : 1.0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isJustUnlocked
                ? const Color(0xFF0284C7)
                : (selected
                    ? GameColors.accentSky
                    : (isMapBest
                        ? const Color(0xFF22C55E)
                        : GameColors.panelBorder.withValues(alpha: 0.14))),
            width: isJustUnlocked || selected || isMapBest ? 2.2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isJustUnlocked
                  ? const Color(0x380284C7)
                  : const Color(0x140F2744),
              blurRadius: isJustUnlocked ? 18 : 14,
              offset: const Offset(0, 4),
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
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: skin.rarity.bgColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: skin.rarity.borderColor),
                          ),
                          child: Text(
                            skin.rarity.label,
                            style: TextStyle(
                              color: skin.rarity.color,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${skin.role} · ${skin.homeBiomeName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (price == 0 || unlocked)
                          Text(
                            price == 0
                                ? (upgradeLevel > 0
                                    ? 'Starter · Lv$upgradeLevel'
                                    : 'Starter')
                                : (upgradeLevel > 0
                                    ? 'Unlocked · Lv$upgradeLevel'
                                    : 'Unlocked'),
                            style: const TextStyle(
                              color: GameColors.pipeMid,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          )
                        else
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$price',
                                style: TextStyle(
                                  color: canAfford
                                      ? const Color(0xFF0284C7)
                                      : const Color(0xFF64748B),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const DiamondIcon(size: 12),
                            ],
                          ),
                      ],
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
                  Color(0xFF0284C7),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: canAfford
                  ? const Color(0xFF0284C7)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => _handlePurchaseGarageBird(skin),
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
                    border: canAfford
                        ? null
                        : Border.all(
                            color: GameColors.panelBorder.withValues(alpha: 0.14),
                          ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          canAfford
                              ? 'Unlock · $price'
                              : 'Need $deficit more ($_diamonds/$price)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: canAfford
                                ? Colors.white
                                : const Color(0xFF64748B),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const DiamondIcon(size: 12),
                    ],
                  ),
                ),
              ),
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
                          ? const Color(0xFF0284C7)
                          : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: isMaxUpgrade
                        ? null
                        : () => _handleUpgradeBird(skin.name, skin.label),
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
                      child: isMaxUpgrade
                          ? const Text(
                              'MAX Lv5',
                              style: TextStyle(
                                color: Color(0xFF15803D),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Up +1 · $upgradeCost',
                                  style: TextStyle(
                                    color: canUpgrade
                                        ? Colors.white
                                        : const Color(0xFF64748B),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const DiamondIcon(size: 11),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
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

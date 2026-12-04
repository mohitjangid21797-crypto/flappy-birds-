import 'package:material_ui/material_ui.dart';

import 'game_config.dart';
import 'game_state.dart';
import 'pixel_sprites.dart';

class BirdShop extends StatelessWidget {
  const BirdShop({
    super.key,
    required this.totalHearts,
    required this.spentHearts,
    required this.purchasedBirds,
    required this.selectedPremiumSkin,
    required this.shopFeedback,
    required this.onPurchasePremiumSkin,
    required this.onSelectPremiumSkin,
    this.birdUpgrades = const <String, int>{},
    this.onUpgradePremiumSkin,
  });

  final int totalHearts;
  final int spentHearts;
  final List<String> purchasedBirds;
  final PremiumBirdSkin? selectedPremiumSkin;
  final String? shopFeedback;
  final void Function(PremiumBirdSkin skin, int price) onPurchasePremiumSkin;
  final ValueChanged<PremiumBirdSkin> onSelectPremiumSkin;
  final Map<String, int> birdUpgrades;
  final void Function(PremiumBirdSkin skin, int cost)? onUpgradePremiumSkin;

  @override
  Widget build(BuildContext context) {
    final int availableHearts =
        HeartProgression.availableHearts(totalHearts, spentHearts);
    final int ownedCount = PremiumBirdSkin.values
        .where((PremiumBirdSkin s) =>
            HeartProgression.isPremiumSkinUnlocked(s, purchasedBirds))
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Shop Header & Spendable Heart Wallet
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: GameColors.panelBorder.withValues(alpha: 0.14),
              width: 1.2,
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BIRD SHOP',
                          style: TextStyle(
                            color: GameColors.brandNavy,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$ownedCount/${PremiumBirdSkin.values.length} Premium Skins · Spending keeps Level & Maps unlocked',
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '♥ $availableHearts Available',
                        style: const TextStyle(
                          color: GameColors.heartRed,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '$spentHearts spent · $totalHearts lifetime',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (shopFeedback != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: GameColors.panelBorder.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  child: Text(
                    shopFeedback!,
                    style: const TextStyle(
                      color: Color(0xFF15803D),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool twoCol = constraints.maxWidth >= 680;
            final List<Widget> cards = PremiumBirdSkin.values
                .map((PremiumBirdSkin skin) => _PremiumSkinCard(
                      skin: skin,
                      totalHearts: totalHearts,
                      availableHearts: availableHearts,
                      upgradeLevel: HeartProgression.birdUpgradeLevelFor(
                        skin.name,
                        birdUpgrades,
                      ),
                      owned: HeartProgression.isPremiumSkinUnlocked(
                        skin,
                        purchasedBirds,
                      ),
                      equipped: selectedPremiumSkin == skin,
                      onPurchase: () =>
                          onPurchasePremiumSkin(skin, skin.shopPrice),
                      onEquip: () => onSelectPremiumSkin(skin),
                      onUpgrade: onUpgradePremiumSkin == null
                          ? null
                          : (int cost) => onUpgradePremiumSkin!(skin, cost),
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
    );
  }
}

class _PremiumSkinCard extends StatelessWidget {
  const _PremiumSkinCard({
    required this.skin,
    required this.totalHearts,
    required this.availableHearts,
    required this.upgradeLevel,
    required this.owned,
    required this.equipped,
    required this.onPurchase,
    required this.onEquip,
    this.onUpgrade,
  });

  final PremiumBirdSkin skin;
  final int totalHearts;
  final int availableHearts;
  final int upgradeLevel;
  final bool owned;
  final bool equipped;
  final VoidCallback onPurchase;
  final VoidCallback onEquip;
  final ValueChanged<int>? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final ActiveBirdProfile resolved = ActiveBirdProfile.resolve(
      BirdSkin.skyCap,
      skin,
      totalHearts,
      upgradeLevel,
    );
    final bool canAfford = availableHearts >= skin.shopPrice;
    final int deficit = (skin.shopPrice - availableHearts).clamp(0, 999999);
    final double progress = (availableHearts / skin.shopPrice).clamp(0.0, 1.0);
    final int upgradeCost = HeartProgression.birdUpgradeCost(upgradeLevel);
    final bool isMaxUpgrade =
        upgradeLevel >= HeartProgression.maxBirdUpgradeLevel;
    final bool canUpgrade =
        owned && !isMaxUpgrade && availableHearts >= upgradeCost;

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
          color: equipped
              ? GameColors.accentSky
              : (owned
                  ? const Color(0xFF10B981).withValues(alpha: 0.6)
                  : GameColors.panelBorder.withValues(alpha: 0.14)),
          width: equipped ? 2.0 : 1.2,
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
                  painter: BirdPreviewPainter(
                    skin: BirdSkin.skyCap,
                    premiumSkin: skin,
                  ),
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
                          owned ? 'Owned' : '${skin.shopPrice} ♥',
                          style: TextStyle(
                            color: owned
                                ? const Color(0xFF10B981)
                                : (canAfford
                                    ? GameColors.heartRed
                                    : const Color(0xFF64748B)),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${skin.role} · Premium Edition',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      skin.modifierBadges.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF0369A1),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
                child: _ShopStatBar(
                  label: 'Glide',
                  value: glideScore,
                  color: const Color(0xFF0EA5E9),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ShopStatBar(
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
                child: _ShopStatBar(
                  label: 'Agility',
                  value: agilityScore,
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ShopStatBar(
                  label: 'Magnet',
                  value: magnetScore,
                  color: GameColors.heartRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Start ${resolved.startingHearts}♥ · Max ${resolved.maxHearts}♥ · ${resolved.invulnDuration.toStringAsFixed(2)}s Shield · Bonus ♥/${resolved.heartChargeBonusEvery}p',
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (!owned) ...[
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
            const SizedBox(height: 8),
            Material(
              color: canAfford
                  ? GameColors.heartRed
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onPurchase,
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
                            color:
                                GameColors.panelBorder.withValues(alpha: 0.14),
                          ),
                  ),
                  child: Text(
                    canAfford
                        ? 'Unlock · ${skin.shopPrice} ♥'
                        : 'Need $deficit more ♥ ($availableHearts/${skin.shopPrice} ♥)',
                    style: TextStyle(
                      color:
                          canAfford ? Colors.white : const Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: equipped ? GameColors.brandNavy : GameColors.accentSky,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onEquip,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        child: Text(
                          equipped ? 'Equipped · Fly' : 'Equip Skin',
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
                if (onUpgrade != null) ...[
                  const SizedBox(width: 8),
                  Material(
                    color: isMaxUpgrade
                        ? const Color(0xFFECFDF5)
                        : (canUpgrade
                            ? GameColors.heartRed
                            : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: isMaxUpgrade ? null : () => onUpgrade!(upgradeCost),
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
                          isMaxUpgrade
                              ? 'MAX Lv5'
                              : 'Up +1 · $upgradeCost ♥',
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
              ],
            ),
        ],
      ),
    );
  }
}

class _ShopStatBar extends StatelessWidget {
  const _ShopStatBar({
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

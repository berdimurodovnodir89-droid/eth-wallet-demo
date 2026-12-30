import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../widgets/eth_coin.dart';
import '../widgets/price_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  final List<Key> _floats = [];

  void _onTap(TapDownDetails d) {
    Store.I.tap();
    setState(() => _floats.add(UniqueKey()));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _claimDaily() async {
    final s = Store.I;
    if (!s.canClaimDaily) {
      _snack('Kunlik bonus 24 soatda bir marta olinadi');
      return;
    }
    final r = await s.claimDaily();
    _reward('Kunlik bonus 🎁', r, 'Streak: ${s.streak} kun');
  }

  void _spin() async {
    final s = Store.I;
    if (!s.canSpin) {
      _snack('Omad charxi kuniga bir marta');
      return;
    }
    final r = await s.spin();
    _reward('Omad charxi 🎡', r, 'Tabriklaymiz!');
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _reward(String title, double amount, String sub) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(color: AppColors.text)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('+${amount.toStringAsFixed(4)} ETH',
                style: const TextStyle(color: AppColors.purpleLight, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(sub, style: const TextStyle(color: AppColors.textDim)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Zo‘r!')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    return AnimatedBuilder(
      animation: s,
      builder: (_, __) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.purple.withOpacity(0.2),
                  child: const Icon(Icons.person, color: AppColors.purpleLight),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Xush kelibsiz', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    Text(s.fullName,
                        style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Spacer(),
                const DemoBadge(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: _LevelCard(level: s.level, progress: s.levelProgress, toNext: s.tapsToNextLevel),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                children: [
                  Text(s.balance.toStringAsFixed(4),
                      style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: AppColors.text)),
                  const Text('ETH', style: TextStyle(color: AppColors.textDim)),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 230,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        GestureDetector(
                          onTapDown: _onTap,
                          child: ScaleTransition(
                            scale: Tween(begin: 0.97, end: 1.03)
                                .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
                            child: EthCoin(size: 200),
                          ),
                        ),
                        ..._floats.map((k) => _FloatingPlus(
                              key: k,
                              onDone: () => setState(() => _floats.remove(k)),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _BonusButton(
                          icon: Icons.card_giftcard,
                          label: 'Kunlik bonus',
                          active: s.canClaimDaily,
                          onTap: _claimDaily,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _BonusButton(
                          icon: Icons.casino,
                          label: 'Omad charxi',
                          active: s.canSpin,
                          onTap: _spin,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const PriceChart(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int level;
  final double progress;
  final int toNext;
  const _LevelCard({required this.level, required this.progress, required this.toNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: glass(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.military_tech, color: AppColors.purpleLight, size: 20),
              const SizedBox(width: 8),
              Text('Daraja $level',
                  style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              Text('Keyingi darajagacha $toNext',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: const AlwaysStoppedAnimation(AppColors.purple),
            ),
          ),
        ],
      ),
    );
  }
}

class _BonusButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _BonusButton({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(colors: [AppColors.purple, AppColors.purpleDark])
              : null,
          color: active ? null : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          children: [
            Icon(icon, color: active ? Colors.white : AppColors.textDim),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    color: active ? Colors.white : AppColors.textDim,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            Text(active ? 'Tayyor' : 'Keyinroq',
                style: TextStyle(color: active ? Colors.white70 : AppColors.textDim, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _FloatingPlus extends StatefulWidget {
  final VoidCallback onDone;
  const _FloatingPlus({super.key, required this.onDone});
  @override
  State<_FloatingPlus> createState() => _FloatingPlusState();
}

class _FloatingPlusState extends State<_FloatingPlus> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  late final double _wobble = (math.Random().nextDouble() - 0.5) * 80;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((st) {
      if (st == AnimationStatus.completed) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;
        return Positioned(
          top: 60 - 70 * t,
          child: Transform.translate(
            offset: Offset(_wobble * t, 0),
            child: Opacity(
              opacity: (1 - t).clamp(0, 1),
              child: const Text('+0.0001',
                  style: TextStyle(color: AppColors.purpleLight, fontWeight: FontWeight.bold, fontSize: 20)),
            ),
          ),
        );
      },
    );
  }
}

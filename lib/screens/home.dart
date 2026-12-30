import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../widgets/eth_coin.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  final List<_Float> _floats = [];

  void _onTap(TapDownDetails d) {
    Store.I.tap();
    setState(() {
      _floats.add(_Float(key: UniqueKey(), dx: d.localPosition.dx));
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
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
          Expanded(
            child: GestureDetector(
              onTapDown: _onTap,
              behavior: HitTestBehavior.opaque,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(s.balance.toStringAsFixed(4),
                          style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: AppColors.text)),
                      const Text('ETH (namuna balans)', style: TextStyle(color: AppColors.textDim)),
                      const SizedBox(height: 36),
                      ScaleTransition(
                        scale: Tween(begin: 0.97, end: 1.03).animate(
                            CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
                        child: EthCoin(size: 220),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: glass(radius: 30),
                        child: const Text('Tangani bosing — ETH yig‘asiz',
                            style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),
                      Text('Jami bosishlar: ${s.taps}', style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
                    ],
                  ),
                  ..._floats.map((f) => _FloatingPlus(
                        key: f.key,
                        dx: f.dx,
                        onDone: () => setState(() => _floats.remove(f)),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _Float {
  final Key key;
  final double dx;
  _Float({required this.key, required this.dx});
}

class _FloatingPlus extends StatefulWidget {
  final double dx;
  final VoidCallback onDone;
  const _FloatingPlus({super.key, required this.dx, required this.onDone});
  @override
  State<_FloatingPlus> createState() => _FloatingPlusState();
}

class _FloatingPlusState extends State<_FloatingPlus> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  late final double _wobble = (math.Random().nextDouble() - 0.5) * 40;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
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
          left: widget.dx + _wobble * t,
          top: MediaQuery.of(context).size.height * 0.30 - 160 * t,
          child: Opacity(
            opacity: (1 - t).clamp(0, 1),
            child: const Text('+0.0001',
                style: TextStyle(color: AppColors.purpleLight, fontWeight: FontWeight.bold, fontSize: 20)),
          ),
        );
      },
    );
  }
}

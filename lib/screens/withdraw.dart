import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../store.dart';
import '../widgets/bank_card.dart';

const kDemoPin = '7275';
const kMinWithdraw = 0.0005;

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});
  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _amount = TextEditingController();
  DemoCard? _card;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!Store.I.canWithdraw && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _amount.dispose();
    super.dispose();
  }

  void _setPercent(double p) {
    final s = Store.I;
    _amount.text = (s.balance * p).toStringAsFixed(4);
    HapticFeedback.selectionClick();
    setState(() {});
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _continue() async {
    final s = Store.I;
    final amt = double.tryParse(_amount.text.replaceAll(',', '.')) ?? 0;
    if (s.cards.isEmpty) {
      _snack('Avval "Kartalar" bo‘limidan karta qo‘shing');
      return;
    }
    if (_card == null) {
      _snack('Pul yechish uchun kartani tanlang');
      return;
    }
    if (amt < kMinWithdraw) {
      _snack('Eng kami ${kMinWithdraw.toStringAsFixed(4)} ETH');
      return;
    }
    if (amt > s.balance) {
      _snack('Balansda yetarli ETH yo‘q');
      return;
    }
    if (!s.canWithdraw) {
      _snack('Yechish kuniga bir marta');
      return;
    }
    final ok = await _confirm(amt);
    if (ok != true || !mounted) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => PinScreen(
        onOk: () async {
          await s.withdraw(amt, _card!);
          if (mounted) {
            Navigator.pop(context);
            _amount.clear();
            setState(() {});
            _showSuccess(amt);
          }
        },
      ),
    ));
  }

  Future<bool?> _confirm(double amt) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tasdiqlaysizmi?', style: TextStyle(color: AppColors.text)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('Summa', '${amt.toStringAsFixed(4)} ETH'),
            const SizedBox(height: 8),
            _row('Karta', '****${_card!.last4}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bekor')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.purple, foregroundColor: Colors.white),
            child: const Text('Tasdiqlash'),
          ),
        ],
      ),
    );
  }

  Widget _row(String a, String b) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(a, style: const TextStyle(color: AppColors.textDim)),
          Text(b, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
        ],
      );

  void _showSuccess(double amt) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(alignment: Alignment.centerRight, child: DemoBadge()),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (_, v, __) => Transform.scale(
                scale: v,
                child: const Icon(Icons.check_circle, color: AppColors.green, size: 64),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Yechish yakunlandi',
                style: TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${amt.toStringAsFixed(4)} ETH ****${_card!.last4} kartaga 48 soat ichida yechiladi (mashq).',
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Yopish')),
        ],
      ),
    );
  }

  void _editTarget() {
    final c = TextEditingController(text: Store.I.target > 0 ? Store.I.target.toStringAsFixed(4) : '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Maqsad summa', style: TextStyle(color: AppColors.text)),
        content: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: AppColors.text),
          decoration: const InputDecoration(hintText: '0.0100', hintStyle: TextStyle(color: AppColors.textDim)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Store.I.setTarget(0);
              Navigator.pop(context);
            },
            child: const Text('O‘chirish', style: TextStyle(color: AppColors.danger)),
          ),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(c.text.replaceAll(',', '.')) ?? 0;
              Store.I.setTarget(v);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.purple, foregroundColor: Colors.white),
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    return AnimatedBuilder(
      animation: s,
      builder: (_, __) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Row(children: [
              Text('Pul yechish', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.text)),
              Spacer(),
              DemoBadge(),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: purpleCard(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mavjud balans', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text('${s.balance.toStringAsFixed(4)} ETH',
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _targetCard(s),
            const SizedBox(height: 20),
            const Text('Summa (ETH)', style: TextStyle(color: AppColors.textDim)),
            const SizedBox(height: 8),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: AppColors.text, fontSize: 18),
              decoration: InputDecoration(
                hintText: '0.0000',
                hintStyle: const TextStyle(color: AppColors.textDim),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.purple)),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _chip('25%', () => _setPercent(0.25)),
                const SizedBox(width: 8),
                _chip('50%', () => _setPercent(0.50)),
                const SizedBox(width: 8),
                _chip('Hammasi', () => _setPercent(1.0)),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Kartani tanlang', style: TextStyle(color: AppColors.textDim)),
            const SizedBox(height: 10),
            if (s.cards.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: glass(radius: 14),
                child: const Text('Karta yo‘q. "Kartalar" bo‘limidan qo‘shing.',
                    style: TextStyle(color: AppColors.textDim)),
              )
            else
              ...s.cards.map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _card = c);
                      },
                      child: AnimatedScale(
                        scale: _card?.id == c.id ? 1.0 : 0.96,
                        duration: const Duration(milliseconds: 180),
                        child: BankCard(card: c, selected: _card?.id == c.id),
                      ),
                    ),
                  )),
            const SizedBox(height: 10),
            _withdrawButton(s),
            const SizedBox(height: 24),
            if (s.withdrawals.isNotEmpty) ...[
              const Text('Oxirgi yechishlar',
                  style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              ...s.withdrawals.take(3).map((t) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: glass(radius: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.north_east, color: AppColors.purpleLight, size: 18),
                        const SizedBox(width: 10),
                        Expanded(child: Text(t.title, style: const TextStyle(color: AppColors.text, fontSize: 13))),
                        Text(t.amount.toStringAsFixed(4),
                            style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _targetCard(Store s) {
    if (s.target <= 0) {
      return GestureDetector(
        onTap: _editTarget,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: glass(radius: 16),
          child: const Row(children: [
            Icon(Icons.flag_outlined, color: AppColors.purpleLight, size: 20),
            SizedBox(width: 10),
            Text('Maqsad summa qo‘yish', style: TextStyle(color: AppColors.text)),
            Spacer(),
            Icon(Icons.add, color: AppColors.textDim, size: 18),
          ]),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: glass(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag, color: AppColors.purpleLight, size: 20),
              const SizedBox(width: 8),
              const Text('Maqsad', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('${s.balance.toStringAsFixed(4)} / ${s.target.toStringAsFixed(4)} ETH',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
              const SizedBox(width: 8),
              GestureDetector(onTap: _editTarget, child: const Icon(Icons.edit, color: AppColors.textDim, size: 16)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: s.targetProgress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation(s.targetReached ? AppColors.green : AppColors.purple),
            ),
          ),
          if (s.targetReached) ...[
            const SizedBox(height: 8),
            const Text('🎯 Maqsadga yetdingiz! Yechishingiz mumkin.',
                style: TextStyle(color: AppColors.green, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ],
        ],
      ),
    );
  }

  Widget _chip(String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Text(label, style: const TextStyle(color: AppColors.purpleLight, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _withdrawButton(Store s) {
    final blocked = !s.canWithdraw;
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: blocked ? null : _continue,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.purple,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.white.withOpacity(0.07),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: blocked
            ? Text('Keyingi yechish: ${_fmt(s.withdrawWait)}',
                style: const TextStyle(color: AppColors.textDim, fontSize: 15, fontWeight: FontWeight.w600))
            : const Text('Davom etish', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ======================= PIN EKRANI =======================
class PinScreen extends StatefulWidget {
  final Future<void> Function() onOk;
  const PinScreen({super.key, required this.onOk});
  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  String? _error;

  void _press(String d) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length == 4) _check();
  }

  void _del() => setState(() => _pin = _pin.isEmpty ? _pin : _pin.substring(0, _pin.length - 1));

  Future<void> _check() async {
    await Future.delayed(const Duration(milliseconds: 150));
    if (_pin == kDemoPin) {
      await widget.onOk();
    } else {
      setState(() {
        _error = 'PIN noto‘g‘ri';
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: appBackground(),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: AppColors.text),
                ),
              ),
              const Spacer(),
              Image.asset('assets/eth_logo.png', width: 80, height: 80),
              const SizedBox(height: 20),
              const Text('PIN-kodni kiriting',
                  style: TextStyle(color: AppColors.text, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Pul yechishni tasdiqlash uchun',
                  style: TextStyle(color: AppColors.textDim)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _pin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? AppColors.purpleLight : Colors.transparent,
                      border: Border.all(color: AppColors.purpleLight, width: 2),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 20,
                child: Text(_error ?? '',
                    style: TextStyle(color: _error != null ? AppColors.danger : AppColors.textDim, fontSize: 12.5)),
              ),
              const Spacer(),
              _Keypad(onDigit: _press, onDelete: _del),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;
  const _Keypad({required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 24,
        childAspectRatio: 1.5,
        physics: const NeverScrollableScrollPhysics(),
        children: keys.map((k) {
          if (k.isEmpty) return const SizedBox();
          if (k == 'del') {
            return InkWell(
              onTap: onDelete,
              borderRadius: BorderRadius.circular(40),
              child: const Icon(Icons.backspace_outlined, color: AppColors.text),
            );
          }
          return InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onDigit(k);
            },
            borderRadius: BorderRadius.circular(40),
            child: Container(
              alignment: Alignment.center,
              child: Text(k, style: const TextStyle(color: AppColors.text, fontSize: 28, fontWeight: FontWeight.w600)),
            ),
          );
        }).toList(),
      ),
    );
  }
}

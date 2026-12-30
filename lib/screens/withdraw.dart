import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../store.dart';
import '../widgets/bank_card.dart';

const kDemoPin = '7275';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});
  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _amount = TextEditingController();
  DemoCard? _card;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _continue() {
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
    if (amt <= 0) {
      _snack('Summani kiriting');
      return;
    }
    if (amt > s.balance) {
      _snack('Balansda yetarli ETH yo‘q');
      return;
    }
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

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _showSuccess(double amt) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.check_circle, color: AppColors.green),
          SizedBox(width: 10),
          Text('Bajarildi', style: TextStyle(color: AppColors.text)),
        ]),
        content: Text(
          '${amt.toStringAsFixed(4)} ETH namuna tarzda ****${_card!.last4} kartaga yechildi.\n\nBu namuna ilova — haqiqiy pul o‘tkazilmaydi.',
          style: const TextStyle(color: AppColors.textDim),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Yopish')),
        ],
      ),
    );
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
                suffixIcon: TextButton(
                  onPressed: () => _amount.text = s.balance.toStringAsFixed(4),
                  child: const Text('Hammasi', style: TextStyle(color: AppColors.purpleLight)),
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.purple)),
              ),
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
                      onTap: () => setState(() => _card = c),
                      child: BankCard(card: c, selected: _card?.id == c.id),
                    ),
                  )),
            const SizedBox(height: 10),
            SizedBox(
              height: 54,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Davom etish', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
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
        _error = 'PIN noto‘g‘ri. Namuna PIN: $kDemoPin';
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
                child: Text(_error ?? 'Namuna PIN: $kDemoPin',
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

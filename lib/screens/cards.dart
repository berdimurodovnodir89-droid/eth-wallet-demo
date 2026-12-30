import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../store.dart';
import '../widgets/bank_card.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    return AnimatedBuilder(
      animation: s,
      builder: (_, __) => Column(
        children: [
          const _Header(),
          Expanded(
            child: s.cards.isEmpty
                ? _empty(context)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: s.cards.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (_, i) {
                      final c = s.cards[i];
                      return Dismissible(
                        key: ValueKey(c.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                              color: AppColors.danger.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                          child: const Icon(Icons.delete, color: AppColors.danger),
                        ),
                        onDismissed: (_) => s.removeCard(c.id),
                        child: BankCard(card: c),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              height: 52,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showAdd(context),
                icon: const Icon(Icons.add),
                label: const Text('Yangi karta qo‘shish', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.credit_card_off, size: 72, color: AppColors.textDim.withOpacity(0.5)),
            const SizedBox(height: 16),
            const Text('Hali karta qo‘shilmagan', style: TextStyle(color: AppColors.textDim)),
          ],
        ),
      );

  void _showAdd(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg2,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AddCardSheet(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
        child: Row(
          children: [
            Text('Kartalarim', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.text)),
            Spacer(),
            DemoBadge(),
          ],
        ),
      );
}

class _AddCardSheet extends StatefulWidget {
  const _AddCardSheet();
  @override
  State<_AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<_AddCardSheet> {
  final _form = GlobalKey<FormState>();
  final _holder = TextEditingController(text: Store.I.fullName);
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  int _color = 0;

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    super.dispose();
  }

  InputDecoration _dec(String l) => InputDecoration(
        labelText: l,
        labelStyle: const TextStyle(color: AppColors.textDim),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.purple)),
      );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final digits = _number.text.replaceAll(RegExp(r'\D'), '');
    final last4 = digits.length >= 4 ? digits.substring(digits.length - 4) : digits.padLeft(4, '0');
    Store.I.addCard(DemoCard(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      holder: _holder.text.trim().isEmpty ? 'Egasi' : _holder.text.trim(),
      last4: last4,
      expiry: _expiry.text.trim().isEmpty ? '12/29' : _expiry.text.trim(),
      colorIndex: _color,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 16),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(
                    color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              const Text('Yangi karta', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.text)),
              const SizedBox(height: 4),
              const Text('Namuna karta — faqat oxirgi 4 raqam ko‘rsatish uchun saqlanadi.',
                  style: TextStyle(color: AppColors.textDim, fontSize: 12.5)),
              const SizedBox(height: 16),
              TextFormField(controller: _holder, style: const TextStyle(color: AppColors.text), decoration: _dec('Karta egasi')),
              const SizedBox(height: 12),
              TextFormField(
                controller: _number,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.text),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
                decoration: _dec('Karta raqami (namuna)'),
                validator: (v) => (v == null || v.replaceAll(RegExp(r'\D'), '').length < 4) ? 'Kamida 4 raqam' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _expiry,
                style: const TextStyle(color: AppColors.text),
                inputFormatters: [LengthLimitingTextInputFormatter(5)],
                decoration: _dec('Amal qilish muddati (OO/YY)'),
              ),
              const SizedBox(height: 16),
              Row(
                children: List.generate(BankCard.palettes.length, (i) {
                  final pal = BankCard.palettes[i];
                  return GestureDetector(
                    onTap: () => setState(() => _color = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: pal),
                        shape: BoxShape.circle,
                        border: Border.all(color: _color == i ? AppColors.purpleLight : Colors.transparent, width: 3),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Saqlash', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

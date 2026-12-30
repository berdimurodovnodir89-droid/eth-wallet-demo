import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../store.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
              Text('Profil', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.text)),
              Spacer(),
              DemoBadge(),
            ]),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppColors.purple.withOpacity(0.5), blurRadius: 30)],
                    ),
                    child: CircleAvatar(
                      radius: 46,
                      backgroundColor: AppColors.purple.withOpacity(0.25),
                      child: const Icon(Icons.person, color: AppColors.purpleLight, size: 48),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(s.fullName,
                      style: const TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(s.phone, style: const TextStyle(color: AppColors.textDim)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: _stat('Balans', '${s.balance.toStringAsFixed(4)} ETH')),
              const SizedBox(width: 12),
              Expanded(child: _stat('Bosishlar', '${s.taps}')),
            ]),
            const SizedBox(height: 12),
            _stat('Kartalar soni', '${s.cards.length}'),
            const SizedBox(height: 24),
            const Text('Oxirgi amallar', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            if (s.txs.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: glass(radius: 14),
                child: const Text('Hali amal bajarilmagan', style: TextStyle(color: AppColors.textDim)),
              )
            else
              ...s.txs.take(12).map((t) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: glass(radius: 14),
                    child: Row(
                      children: [
                        Icon(t.amount >= 0 ? Icons.add_circle_outline : Icons.north_east,
                            color: t.amount >= 0 ? AppColors.green : AppColors.purpleLight),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.title, style: const TextStyle(color: AppColors.text)),
                              Text(DateFormat('dd.MM.yyyy HH:mm').format(t.date),
                                  style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
                            ],
                          ),
                        ),
                        Text('${t.amount >= 0 ? '+' : ''}${t.amount.toStringAsFixed(4)}',
                            style: TextStyle(
                                color: t.amount >= 0 ? AppColors.green : AppColors.text,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: glass(radius: 14),
              child: const Row(children: [
                Icon(Icons.info_outline, color: AppColors.purpleLight, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Bu — o‘quv maqsadidagi namuna ilova. Haqiqiy kriptovalyuta, pul yoki bank kartasi bilan ishlamaydi.',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12.5, height: 1.4),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout, color: AppColors.danger),
                label: const Text('Chiqish', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.danger.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => Container(
        padding: const EdgeInsets.all(16),
        decoration: glass(radius: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      );

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Chiqish', style: TextStyle(color: AppColors.text)),
        content: const Text('Barcha namuna ma‘lumotlar o‘chiriladi. Davom etasizmi?',
            style: TextStyle(color: AppColors.textDim)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor')),
          TextButton(
            onPressed: () {
              Store.I.logout();
              Navigator.pop(context);
            },
            child: const Text('Ha', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

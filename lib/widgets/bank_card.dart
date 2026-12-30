import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';

/// Umumiy (generik) bank kartasi ko'rinishi — hech qanday real brend emas.
/// Faqat namuna sifatida oxirgi 4 raqam ko'rsatiladi.
class BankCard extends StatelessWidget {
  final DemoCard card;
  final bool selected;
  const BankCard({super.key, required this.card, this.selected = false});

  static const List<List<Color>> palettes = [
    [Color(0xFF8B3BFF), Color(0xFF5B21B6)],
    [Color(0xFF2563EB), Color(0xFF1E3A8A)],
    [Color(0xFF0EA5A5), Color(0xFF134E4A)],
    [Color(0xFFDB2777), Color(0xFF831843)],
    [Color(0xFF475569), Color(0xFF1E293B)],
  ];

  @override
  Widget build(BuildContext context) {
    final pal = palettes[card.colorIndex % palettes.length];
    return AspectRatio(
      aspectRatio: 1.6,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: pal, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          border: selected ? Border.all(color: AppColors.purpleLight, width: 2.5) : null,
          boxShadow: [BoxShadow(color: pal.first.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('WALLET CARD',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 15)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.25), borderRadius: BorderRadius.circular(8)),
                  child: const Text(kDemoLabel,
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const Spacer(),
            Container(width: 44, height: 32, decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFE9A8), Color(0xFFC9A24B)]),
              borderRadius: BorderRadius.circular(6),
            )),
            const SizedBox(height: 14),
            Text('****  ****  ****  ${card.last4}',
                style: const TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 2, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Egasi', style: TextStyle(color: Colors.white70, fontSize: 10)),
                      Text(card.holder.toUpperCase(),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Amal qiladi', style: TextStyle(color: Colors.white70, fontSize: 10)),
                    Text(card.expiry, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

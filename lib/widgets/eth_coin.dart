import 'package:flutter/material.dart';
import '../theme.dart';

/// Binafsha nurli ETH tangasi (asset logo + glow halqa).
class EthCoin extends StatelessWidget {
  final double size;
  const EthCoin({super.key, this.size = 200});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: AppColors.purple.withOpacity(0.55), blurRadius: 60, spreadRadius: 4),
          BoxShadow(color: AppColors.purpleLight.withOpacity(0.35), blurRadius: 30),
        ],
      ),
      child: Center(
        child: Image.asset('assets/eth_logo.png', width: size * 0.9, height: size * 0.9),
      ),
    );
  }
}

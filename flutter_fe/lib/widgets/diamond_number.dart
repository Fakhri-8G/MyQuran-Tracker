import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

// Nomor berbentuk belah ketupat berwarna emas
class DiamondNumber extends StatelessWidget {
  final int number;

  const DiamondNumber({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: 0.785398, // 45 derajat
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gold, width: 1.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Text(
            '$number',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
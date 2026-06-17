import 'package:flutter/material.dart';
import '../Colors/ColorsApps.dart';

class FiscalLoader extends StatelessWidget {
  final String message;

  const FiscalLoader({super.key, this.message = "Traitement en cours..."});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: CircularProgressIndicator(
                strokeWidth: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                strokeCap: StrokeCap.round,
              ),
            ),
            const Icon(Icons.account_balance, color: AppColors.primary, size: 30),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          message,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
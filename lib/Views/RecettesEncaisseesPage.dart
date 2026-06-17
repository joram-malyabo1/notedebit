import 'package:flutter/material.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';

class RecettesEncaisseesPage extends StatefulWidget {
  final String agentTelephone;
  const RecettesEncaisseesPage({Key? key, required this.agentTelephone}) : super(key: key);

  @override
  State<RecettesEncaisseesPage> createState() => _RecettesEncaisseesPageState();
}

class _RecettesEncaisseesPageState extends State<RecettesEncaisseesPage> {
  Color get _bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get _cardBgColor => Theme.of(context).cardColor;
  Color get _textPrimaryColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
  Color get _textSecondaryColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
  Color get _borderColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2D3748) : AppColors.textSecondary.withOpacity(0.08);

  final LinearGradient _appGradient = const LinearGradient(
    colors: [AppColors.secondary, AppColors.primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text(
          "Recettes Encaissées",
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: _appGradient)),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          children: [
            DelayedAnimation(
              delay: 100,
              child: _buildSummaryCard(),
            ),
            const SizedBox(height: 24),
            Text(
              "Dernières Encaisses",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: _textSecondaryColor,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            _buildListItem("Paiement #PAY-8893", "Mr. Jean-Paul Kakule", "78,000 \$", "Encaissé", Colors.green, 200),
            _buildListItem("Paiement #PAY-8894", "Mme. Marie Kavira", "50,000 \$", "Encaissé", Colors.green, 300),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: _cardBgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Volume total perçu",
                style: TextStyle(color: _textSecondaryColor, fontSize: 14, fontWeight: FontWeight.w500),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), shape: BoxShape.circle),
                child: const Icon(Icons.trending_up_rounded, color: Colors.orange),
              )
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "128,000 \$",
            style: TextStyle(color: _textPrimaryColor, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Taux de réalisation", style: TextStyle(color: _textSecondaryColor, fontSize: 12)),
              const Text("84%", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildListItem(String ref, String payer, String amount, String status, Color statusColor, int delay) {
    return DelayedAnimation(
      delay: delay,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ref, style: TextStyle(color: _textPrimaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(payer, style: TextStyle(color: _textSecondaryColor, fontSize: 12)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(amount, style: TextStyle(color: _textPrimaryColor, fontWeight: FontWeight.w900, fontSize: 14)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';

class DroitsOrdonnancesPage extends StatefulWidget {
  final String agentTelephone;
  const DroitsOrdonnancesPage({Key? key, required this.agentTelephone}) : super(key: key);

  @override
  State<DroitsOrdonnancesPage> createState() => _DroitsOrdonnancesPageState();
}

class _DroitsOrdonnancesPageState extends State<DroitsOrdonnancesPage> {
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
          "Droits Ordonnancés",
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
              "LISTE DES DOSSIERS ORDONNANCÉS",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: _textSecondaryColor,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            _buildListItem("Ordonnancement #2024-0012", "Ets. Kivu Trading", "150,000 \$", "Validé", const Color(0xFF1A237E), 200),
            _buildListItem("Ordonnancement #2024-0013", "SOCIETE GOMA SPOR", "300,000 \$", "En cours", Colors.amber.shade700, 300),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: _appGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Droits Ordonnés",
            style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text(
            "450,000 \$",
            style: TextStyle(color: Colors.white, fontSize: 32, ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("Nombre de dossiers: 12", style: TextStyle(color: Colors.white, fontSize: 12)),
              Icon(Icons.assignment_turned_in_outlined, color: Colors.white70),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildListItem(String ref, String client, String amount, String status, Color statusColor, int delay) {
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
                Text(client, style: TextStyle(color: _textSecondaryColor, fontSize: 12)),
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
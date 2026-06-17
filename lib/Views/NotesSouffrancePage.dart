import 'package:flutter/material.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';

class NotesSouffrancePage extends StatefulWidget {
  final String agentTelephone;
  const NotesSouffrancePage({Key? key, required this.agentTelephone}) : super(key: key);

  @override
  State<NotesSouffrancePage> createState() => _NotesSouffrancePageState();
}

class _NotesSouffrancePageState extends State<NotesSouffrancePage> {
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
          "Notes en Souffrance",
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
              child: _buildWarningHeader(),
            ),
            const SizedBox(height: 24),
            Text(
              "DOSSIERS EN RETARD DE PAIEMENT",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: _textSecondaryColor,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            _buildListItem("Débit #ND-901", "Kivu Hotel & Resort", "50,000 \$", "Retard de 15 jours", Colors.red.shade700, 200),
            _buildListItem("Débit #ND-908", "ETS Simba & Fils", "38,000 \$", "Retard de 30 jours", Colors.red.shade700, 300),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.red.shade50.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.red.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(Icons.history_toggle_off, color: Colors.red.shade700, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "En Souffrance",
                  style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  "Total restant : 88,000 \$ pour 2 dossiers non liquidés.",
                  style: TextStyle(color: _textPrimaryColor, fontSize: 12),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildListItem(String ref, String client, String amount, String duration, Color warningColor, int delay) {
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
                Text(
                  duration,
                  style: TextStyle(color: warningColor, fontSize: 11, fontWeight: FontWeight.w600),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
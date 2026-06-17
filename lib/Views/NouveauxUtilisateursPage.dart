import 'package:flutter/material.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';

class NouveauxUtilisateursPage extends StatefulWidget {
  const NouveauxUtilisateursPage({Key? key}) : super(key: key);

  @override
  State<NouveauxUtilisateursPage> createState() => _NouveauxUtilisateursPageState();
}

class _NouveauxUtilisateursPageState extends State<NouveauxUtilisateursPage> {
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
          "Nouveaux Utilisateurs",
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
              child: Text(
                "AGENT EN ATTENTE DE VALIDATION",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: _textSecondaryColor,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildUserItem("Innocent Mugabo", "Innocent.mugabo@dgrnk.cd", "Goma Center", 200),
            _buildUserItem("Sarah Kahambu", "sarah.kahambu@dgrnk.cd", "Butembo Center", 300),
          ],
        ),
      ),
    );
  }

  Widget _buildUserItem(String name, String email, String center, int delay) {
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
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: const Icon(Icons.person_outline, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(color: _textPrimaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(email, style: TextStyle(color: _textSecondaryColor, fontSize: 11)),
                    Text(center, style: TextStyle(color: _textSecondaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.check_circle_outline, color: Colors.green),
              onPressed: () {},
            )
          ],
        ),
      ),
    );
  }
}
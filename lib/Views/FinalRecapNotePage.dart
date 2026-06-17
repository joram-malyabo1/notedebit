// lib/Views/FinalRecapNotePage.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';
import '../Services/auth_service.dart';

class FinalRecapNotePage extends StatelessWidget {
  final Map<String, dynamic> data;

  const FinalRecapNotePage({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 💡 RÈGLE D'OR : Récupérer si le mode sombre est actif
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? const Color(0xFFF8FAFC) : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Fond adaptatif
      appBar: _buildCustomAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // --- LOGO ET ENTÊTE DGRNK ---
            DelayedAnimation(
              delay: 200,
              child: Center(
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Image.asset(
                      'assets/icons/app_icon.png',
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "PROVINCE DU NORD-KIVU",
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          letterSpacing: 1.2,
                          color: textColor
                      ),
                    ),
                    const Text(
                      "DIRECTION GÉNÉRALE DES RECETTES (DGRNK)",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.grey),
                    ),
                    const SizedBox(height: 5),
                    const Divider(thickness: 2, color: AppColors.primary, indent: 120, endIndent: 120),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            // --- SECTION 1 : FINANCES ---
            _buildSectionCard(context, isDark, "DÉTAILS DE LA NOTE DE DEBIT", 400, [
              _infoRow(isDark, "N° Administratif", data['numeroAdministratif'] ?? "-", isHighlight: true),
              _infoRow(isDark, "Lieu & Date", "${data['lieu'] ?? ''}, le ${data['date'] != null ? DateFormat('dd/MM/yyyy').format(data['date']) : '-'}"),
              _infoRow(isDark, "MONTANT TOTAL", "${data['montant'] ?? '0'} ${data['monnaie'] ?? ''}", isHighlight: true),
              _infoRow(isDark, "En toutes lettres", data['montantEnLettre']?.toString() ?? "-"),
              _infoRow(isDark, "Observations", data['observation']?.toString() ?? "Aucune"),
            ]),

            // --- SECTION 2 : IDENTITÉ ASSUJETTI ---
            _buildSectionCard(context, isDark, "IDENTITÉ DE L'ASSUJETTI", 600, [
              _infoRow(isDark, "Nom / Raison Sociale", data['nomRaisonSociale']?.toString() ?? "Inconnu"),
              _infoRow(isDark, "Forme Juridique", data['formeJuridique']?.toString() ?? "-"),
              _infoRow(isDark, "Sigle", data['sigle']?.toString() ?? "-"),

              if (data['nif'] != null && data['nif'].toString().trim().isNotEmpty)
                _infoRow(isDark, "NIF", data['nif'].toString(), isHighlight: true),

              _infoRow(isDark, "N° Impôt", data['numeroImpot'] ?? "-"),
              _infoRow(isDark, "Contact Tél", data['telephone']?.toString() ?? "-"),
              const Divider(height: 30),
              _infoRow(isDark, "Adresse Complète", "${data['ville'] ?? ''}, Com. ${data['commune'] ?? '-'}, Q. ${data['quartier'] ?? '-'}, Av. ${data['avenue'] ?? '-'}, N° ${data['numero'] ?? '-'}"),
            ]),

            // --- SECTION 3 : SERVICE ---
            _buildSectionCard(context, isDark, "SERVICE", 800, [
              _infoRow(isDark, "Service / Secteur", data['service']?.toString() ?? "-"),
              _infoRow(isDark, "Article de Taxe", data['articleLibelle']?.toString() ?? "-", isHighlight: true),
            ]),

            // --- SECTION 4 : AGENT ---
            _buildSectionCard(context, isDark, "AGENT", 1000, [
              _infoRow(isDark, "Agent", data['agentName']?.toString() ?? "Agent DGRNK"),
              _infoRow(isDark, "Téléphone", data['agentPhone']?.toString() ?? "-"),
              const SizedBox(height: 15),
              const Center(child: Text("Ceci est une prévisualisation avant validation système.", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.orange, fontWeight: FontWeight.bold))),
            ]),

            const SizedBox(height: 35),

            // --- BOUTON DE VALIDATION FINALE ---
            DelayedAnimation(
              delay: 1200,
              child: Container(
                width: double.infinity,
                height: 65,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 0,
                  ),
                  onPressed: () => _finishProcess(context),
                  icon: const Icon(Icons.cloud_upload_rounded, color: Colors.white, size: 28),
                  label: const Text("VALIDER ET ENVOYER LA NOTE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5)),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildCustomAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(80),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
        ),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text("VÉRIFICATION FINALE", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1)),
        ),
      ),
    );
  }

  void _finishProcess(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildProfessionalLoader(context),
    );

    final result = await AuthService.postNoteDebit(data);

    if (context.mounted) Navigator.pop(context);

    final String? responseCode = result['responseCode'];
    final String responseMessage = result['responseMessage']?.toString() ?? "";

    if (responseCode == "00" ||
        result['status'] == "success" ||
        (responseCode == null && responseMessage.contains("Nouveau assujetti"))) {
      _showSuccessDialog(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Échec : ${result['responseMessage'] ?? 'Erreur de communication avec le serveur'}"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildProfessionalLoader(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor, // Dialog adaptatif
            borderRadius: BorderRadius.circular(25)
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 5),
            const SizedBox(height: 25),
            Text(
                "Envoi de la note .......",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.primary
                )
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor, // Alerte adaptative
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            const Text("ENVOI RÉUSSI !", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primary)),
            Text(
                "Note enregistrée avec succès.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : Colors.grey)
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text("RETOUR AU TABLEAU DE BORD", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, bool isDark, String title, int delay, List<Widget> children) {
    return DelayedAnimation(
      delay: delay,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor, // Fond de carte adaptatif
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
                color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 10)
            )
          ],
          border: const Border(left: BorderSide(color: AppColors.primary, width: 6)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
          const SizedBox(height: 18),
          ...children,
        ]),
      ),
    );
  }

  Widget _infoRow(bool isDark, String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 120,
            child: Text(
                "$label :",
                style: TextStyle(
                    fontSize: 11,
                    color: isDark ? const Color(0xFF94A3B8) : Colors.grey,
                    fontWeight: FontWeight.w600
                )
            )
        ),
        Expanded(
            child: Text(
                value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w700,
                    color: isHighlight ? AppColors.primary : (isDark ? const Color(0xFFF8FAFC) : Colors.black87)
                )
            )
        ),
      ]),
    );
  }
}
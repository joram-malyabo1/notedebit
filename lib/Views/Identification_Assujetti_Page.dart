import 'package:flutter/material.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';
import '../Components/FiscalLoader.dart';
import '../Services/auth_service.dart';
import 'EtablirNoteDebitPage.dart';

class IdentificationAssujettiPage extends StatefulWidget {
  final String agentTelephone;
  final String agentNom;
  final Map<String, dynamic> serviceTaxes;

  const IdentificationAssujettiPage({
    Key? key,
    required this.agentTelephone,
    required this.agentNom,
    required this.serviceTaxes,
  }) : super(key: key);

  @override
  State<IdentificationAssujettiPage> createState() => _IdentificationAssujettiPageState();
}

class _IdentificationAssujettiPageState extends State<IdentificationAssujettiPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  bool _hasSearched = false;
  List<dynamic> _searchResults = [];

  // Détecter si le mode sombre est actif via le BuildContext
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  // Getters de couleurs dynamiques et adaptatifs
  Color get _bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get _cardBgColor => Theme.of(context).cardColor;
  Color get _inputBgColor => _isDark ? const Color(0xFF2D3748) : AppColors.background;
  Color get _textPrimaryColor => _isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
  Color get _textSecondaryColor => _isDark ? const Color(0xFF94A3B8) : Colors.grey;
  Color get _borderColor => _isDark ? const Color(0xFF2D3748) : Colors.green.withOpacity(0.15);
  Color get _iconColor => _isDark ? AppColors.secondary : AppColors.primary;

  void _handleSearch() async {
    String query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = false;
      _searchResults = [];
    });

    try {
      final response = await AuthService.searchAssujetti(query, widget.agentTelephone);

      setState(() {
        _isLoading = false;
        _hasSearched = true;

        if (response['responseCode'] == "00") {
          _searchResults = response['data'] ?? [];
        } else {
          _searchResults = [];
        }
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasSearched = true;
        _searchResults = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur de connexion au serveur"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor, // Couleur dynamique
      appBar: _buildProfessionalAppBar(),
      body: Column(
        children: [
          _buildSearchHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: _isLoading
                    ? Padding(
                  padding: const EdgeInsets.only(top: 50),
                  child: FiscalLoader(message: "Recherche dans le répertoire..."),
                )
                    : (_hasSearched ? _buildResultSection() : _buildWaitingIllustration()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildProfessionalAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(100),
      child: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white, size: 25),
        title: const Column(
          children: [
            Text("PROCÉDURE DE LA NOTE DE DEBIT", style: TextStyle(fontSize: 10, color: Colors.white70, letterSpacing: 1.5)),
            Text("IDENTIFICATION", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(45))),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return DelayedAnimation(
      delay: 100,
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: _cardBgColor, // Couleur dynamique
          borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
                color: _isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.05),
                blurRadius: 10
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                "Rechercher un Contribuable",
                style: TextStyle(fontWeight: FontWeight.bold, color: _iconColor)
            ),
            const SizedBox(height: 15),
            Container(
              decoration: BoxDecoration(color: _inputBgColor, borderRadius: BorderRadius.circular(15)), // Couleur dynamique
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: _textPrimaryColor), // Couleur dynamique de saisie
                decoration: InputDecoration(
                  hintText: "Saisir le nom de l'assujetti ou NIF",
                  hintStyle: TextStyle(color: _textSecondaryColor.withOpacity(0.7)),
                  prefixIcon: Icon(Icons.person_search, color: _iconColor),
                  suffixIcon: IconButton(
                    onPressed: _handleSearch,
                    icon: Icon(Icons.arrow_circle_right, color: _iconColor, size: 35),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onSubmitted: (_) => _handleSearch(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    if (_searchResults.isEmpty) {
      return _buildNoResultOption();
    }

    return Column(
      children: [
        ..._searchResults.map((assujetti) => _buildAssujettiItem(assujetti)).toList(),
        const SizedBox(height: 15),
        Divider(color: _textSecondaryColor.withOpacity(0.3), thickness: 0.5),
        const SizedBox(height: 15),
        DelayedAnimation(
          delay: 400,
          child: Column(
            children: [
              Text(
                "L'assujetti recherché n'est pas dans cette liste ?",
                style: TextStyle(color: _textSecondaryColor, fontSize: 13, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange.shade700,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.person_add, color: Colors.white),
                  onPressed: () => _goToWizard(null),
                  label: const Text(
                    "PROCÉDER COMME NOUVEL ASSUJETTI",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildAssujettiItem(Map<String, dynamic> item) {
    return DelayedAnimation(
      delay: 200,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _cardBgColor, // Couleur dynamique
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _borderColor, width: 1), // Couleur dynamique
          boxShadow: [
            BoxShadow(
                color: _isDark ? Colors.black.withOpacity(0.1) : Colors.black.withOpacity(0.02),
                blurRadius: 6
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: _iconColor,
                  child: const Icon(Icons.business, size: 20, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['nomOuRs'] ?? "Inconnu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _iconColor)),
                      Text("N° Dossier : ${item['numeroDossier'] ?? 'N/A'}", style: TextStyle(color: _textSecondaryColor, fontSize: 12)),
                    ],
                  ),
                )
              ],
            ),
            const Divider(height: 18),
            _infoRow(Icons.location_city, "Ville", item['ville'] ?? "-"),
            _infoRow(Icons.layers, "Quartier", item['quartier'] ?? "-"),
            _infoRow(Icons.add_road, "Avenue", item['avenue'] ?? "-"),
            _infoRow(Icons.home, "N° Parcelle / Maison", item['numero'] ?? "-"),
            _infoRow(Icons.phone, "Téléphone", item['tel'] ?? "-"),
            _infoRow(Icons.email, "Email", item['email'] ?? "-"),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                onPressed: () => _goToWizard(item),
                child: const Text("SÉLECTIONNER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultOption() {
    return DelayedAnimation(
      delay: 200,
      child: Column(
        children: [
          const Icon(Icons.person_off_outlined, size: 60, color: Colors.orange),
          const SizedBox(height: 10),
          Text(
              "Aucun assujetti trouvé dans le répertoire",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _textPrimaryColor)
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => _goToWizard(null),
            child: const Text("PROCÉDER COMME NOUVEL ASSUJETTI", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  void _goToWizard(Map<String, dynamic>? item) {
    Map<String, dynamic> data;

    String? clean(dynamic value) {
      if (value == null) return null;
      String valStr = value.toString().trim();
      if (valStr == "-" || valStr == "null" || valStr.toUpperCase() == "NON ATTRIBUÉ") {
        return "";
      }
      return valStr;
    }

    if (item != null) {
      String? dossierNumber = clean(item['numeroDossier']);

      data = {
        "nomRaisonSociale": clean(item['nomOuRs']) ?? "",
        "nif": (dossierNumber != null && dossierNumber.isNotEmpty) ? dossierNumber : null,
        "numeroImpot": clean(item['numImpot']),
        "rccm": dossierNumber,
        "sigle": clean(item['sigle']),
        "telephone": clean(item['tel']),
        "email": clean(item['email']),
        "ville": clean(item['ville']) ?? "Goma",
        "commune": clean(item['commune']),
        "quartier": clean(item['quartier']),
        "avenue": clean(item['avenue']),
        "numero": clean(item['numero']),
        "formeJuridique": clean(item['formeJuridique']),
      };
    } else {
      data = {
        "nomRaisonSociale": _searchController.text.toUpperCase(),
        "nif": null,
        "numeroImpot": null,
        "rccm": null,
        "sigle": null,
        "telephone": "",
        "email": "",
        "ville": "",
        "commune": "",
        "quartier": "",
        "avenue": "",
        "numero": "",
        "formeJuridique": null,
      };
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EtablirNoteDebitPage(
          agentTelephone: widget.agentTelephone,
          agentNom: widget.agentNom,
          assujettiData: data,
          serviceTaxes: widget.serviceTaxes,
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: _textSecondaryColor),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _textSecondaryColor),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _textPrimaryColor, // Évite que le texte soit illisible en mode sombre
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingIllustration() {
    return Center(
      child: DelayedAnimation(
        delay: 200,
        child: Padding(
          padding: const EdgeInsets.only(top: 100),
          child: Column(
            children: [
              Icon(Icons.search_outlined, size: 80, color: _textSecondaryColor),
              const SizedBox(height: 10),
              Text("Recherchez un nom ou NIF", style: TextStyle(color: _textSecondaryColor))
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';
import '../Services/auth_service.dart';
import 'FinalRecapNotePage.dart';

class EtablirNoteDebitPage extends StatefulWidget {
  final String agentTelephone;
  final String agentNom;
  final Map<String, dynamic> assujettiData;
  final Map<String, dynamic> serviceTaxes;

  const EtablirNoteDebitPage({
    Key? key,
    required this.agentTelephone,
    required this.agentNom,
    required this.assujettiData,
    required this.serviceTaxes,
  }) : super(key: key);

  @override
  State<EtablirNoteDebitPage> createState() => _EtablirNoteDebitPageState();
}

class _EtablirNoteDebitPageState extends State<EtablirNoteDebitPage> {
  int _currentStep = 0;
  final int _totalSteps = 4;
  late bool isExistingAssujetti;

  // --- CONTROLLERS DYNAMIQUES ---
  late TextEditingController _raisonSocialeController;
  late TextEditingController _telephoneClientController;
  late TextEditingController _emailController;
  late TextEditingController _sigleController;
  late TextEditingController _numeroImpotController;
  late TextEditingController _villeController;
  late TextEditingController _communeController;
  late TextEditingController _quartierController;
  late TextEditingController _avenueController;
  late TextEditingController _numParcelleController;

  final _numAdminController = TextEditingController();
  final _montantController = TextEditingController();
  final _montantLettreController = TextEditingController();
  final _lieuController = TextEditingController();
  final _observationController = TextEditingController();

  String? selectedArticle;
  String? selectedArticleLibelle;

  late String selectedService;
  String? selectedForme;
  String? selectedMonnaie;
  DateTime dateEmission = DateTime.now();

  List<dynamic> listeTaxes = [];
  bool _isLoadingTaxes = false;

  final List<String> listeFormes = ["Personne Physique", "Personne Morale"];

  // --- ÉTATS d'ERREURS DYNAMIQUES ---
  bool _errRaisonSociale = false;
  bool _errForme = false;
  bool _errTelephone = false;
  bool _errVille = false;
  bool _errCommune = false;
  bool _errQuartier = false;
  bool _errAvenue = false;
  bool _errArticle = false;
  bool _errNumAdmin = false;
  bool _errMontant = false;
  bool _errMonnaie = false;
  bool _errMontantLettre = false;
  bool _errLieu = false;

  @override
  void initState() {
    super.initState();
    isExistingAssujetti = widget.assujettiData['rccm'] != null &&
        widget.assujettiData['rccm'] != "-" &&
        widget.assujettiData['rccm'].toString().trim().isNotEmpty;

    _currentStep = isExistingAssujetti ? 2 : 0;

    selectedService = widget.serviceTaxes['service'] ?? "Non spécifié";
    listeTaxes = widget.serviceTaxes['taxes'] ?? [];

    String formatVal(dynamic val) {
      if (val == null) return "";
      String str = val.toString().trim();
      return (str == "-" || str == "null" || str.toUpperCase() == "NON ATTRIBUÉ") ? "" : str;
    }

    _raisonSocialeController = TextEditingController(text: formatVal(widget.assujettiData['nomRaisonSociale']));
    _telephoneClientController = TextEditingController(text: formatVal(widget.assujettiData['telephone']));
    _emailController = TextEditingController(text: formatVal(widget.assujettiData['email']));

    String? providedForme = widget.assujettiData['formeJuridique'];
    if (providedForme == "Personne Physique" || providedForme == "Personne Morale") {
      selectedForme = providedForme;
    } else {
      selectedForme = null;
    }

    _sigleController = TextEditingController(text: formatVal(widget.assujettiData['sigle']));
    _numeroImpotController = TextEditingController(text: formatVal(widget.assujettiData['numeroImpot']));

    _villeController = TextEditingController(text: formatVal(widget.assujettiData['ville']));
    _communeController = TextEditingController(text: formatVal(widget.assujettiData['commune']));
    _quartierController = TextEditingController(text: formatVal(widget.assujettiData['quartier']));
    _avenueController = TextEditingController(text: formatVal(widget.assujettiData['avenue']));
    _numParcelleController = TextEditingController(text: formatVal(widget.assujettiData['numero']));
  }

  bool _validateCurrentStep() {
    setState(() {
      _errRaisonSociale = false;
      _errForme = false;
      _errTelephone = false;
      _errVille = false;
      _errCommune = false;
      _errQuartier = false;
      _errAvenue = false;
      _errArticle = false;
      _errNumAdmin = false;
      _errMontant = false;
      _errMonnaie = false;
      _errMontantLettre = false;
      _errLieu = false;
    });

    if (_currentStep == 0) {
      if (_raisonSocialeController.text.trim().isEmpty) {
        setState(() => _errRaisonSociale = true);
        _showErrorSnackBar("Le nom ou la raison sociale est obligatoire.");
        return false;
      }
      if (selectedForme == null) {
        setState(() => _errForme = true);
        _showErrorSnackBar("Veuillez sélectionner une Forme Juridique.");
        return false;
      }
      if (_telephoneClientController.text.trim().isEmpty) {
        setState(() => _errTelephone = true);
        _showErrorSnackBar("Le numéro de téléphone est obligatoire.");
        return false;
      }
    } else if (_currentStep == 1) {
      if (_villeController.text.trim().isEmpty) {
        setState(() => _errVille = true);
        _showErrorSnackBar("La Ville de l'adresse est obligatoire.");
        return false;
      }
      if (_communeController.text.trim().isEmpty) {
        setState(() => _errCommune = true);
        _showErrorSnackBar("La Commune de l'adresse est obligatoire.");
        return false;
      }
      if (_quartierController.text.trim().isEmpty) {
        setState(() => _errQuartier = true);
        _showErrorSnackBar("Le Quartier de l'adresse est obligatoire.");
        return false;
      }
      if (_avenueController.text.trim().isEmpty) {
        setState(() => _errAvenue = true);
        _showErrorSnackBar("L'Avenue de l'adresse est obligatoire.");
        return false;
      }
    } else if (_currentStep == 2) {
      if (selectedArticle == null) {
        setState(() => _errArticle = true);
        _showErrorSnackBar("Veuillez sélectionner un acte de taxe.");
        return false;
      }
    } else if (_currentStep == 3) {
      if (_numAdminController.text.trim().isEmpty) {
        setState(() => _errNumAdmin = true);
        _showErrorSnackBar("Le numéro administratif est obligatoire.");
        return false;
      }
      if (_montantController.text.trim().isEmpty) {
        setState(() => _errMontant = true);
        _showErrorSnackBar("Le montant de la note est obligatoire.");
        return false;
      }
      if (selectedMonnaie == null) {
        setState(() => _errMonnaie = true);
        _showErrorSnackBar("La sélection de la monnaie est obligatoire.");
        return false;
      }
      if (_montantLettreController.text.trim().isEmpty) {
        setState(() => _errMontantLettre = true);
        _showErrorSnackBar("Le montant en lettres est obligatoire.");
        return false;
      }
      if (_lieuController.text.trim().isEmpty) {
        setState(() => _errLieu = true);
        _showErrorSnackBar("Le lieu d'émission est obligatoire.");
        return false;
      }
    }
    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 10),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        action: SnackBarAction(
          label: "Fermer",
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _navigateToRecap() {
    String? cleanField(dynamic text) {
      if (text == null) return null;
      String cleanText = text.toString().trim();
      return (cleanText.isEmpty || cleanText == "-" || cleanText.toUpperCase() == "NON ATTRIBUÉ" || cleanText == "null") ? null : cleanText;
    }

    final Map<String, dynamic> allData = {
      "numeroAdministratif": cleanField(_numAdminController.text),
      "montant": double.tryParse(_montantController.text) ?? 0,
      "monnaie": selectedMonnaie,
      "montantEnLettre": cleanField(_montantLettreController.text),
      "date": dateEmission,
      "lieu": cleanField(_lieuController.text),
      "observation": cleanField(_observationController.text),
      "service": selectedService,
      "article": selectedArticle,
      "articleLibelle": selectedArticleLibelle,
      "nif": cleanField(widget.assujettiData['nif']),
      "nomRaisonSociale": cleanField(_raisonSocialeController.text),
      "telephone": cleanField(_telephoneClientController.text),
      "email": cleanField(_emailController.text),
      "formeJuridique": selectedForme,
      "sigle": cleanField(_sigleController.text),
      "numeroImpot": cleanField(_numeroImpotController.text),
      "rccm": cleanField(widget.assujettiData['rccm']),
      "ville": cleanField(_villeController.text),
      "commune": cleanField(_communeController.text),
      "quartier": cleanField(_quartierController.text),
      "avenue": cleanField(_avenueController.text),
      "numero": cleanField(_numParcelleController.text),
      "agentPhone": widget.agentTelephone,
      "agentName": widget.agentNom,
    };
    Navigator.push(context, MaterialPageRoute(builder: (context) => FinalRecapNotePage(data: allData)));
  }

  @override
  Widget build(BuildContext context) {
    // 💡 RÈGLE D'OR : Récupérer si le mode sombre est actif ou non
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Couleur adaptative
      appBar: _buildAppBarWithProgress(),
      body: Theme(
        data: Theme.of(context).copyWith(
          // Adapter la couleur de sélection du Stepper
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.primary,
          ),
        ),
        child: Stepper(
          physics: const BouncingScrollPhysics(),
          type: StepperType.horizontal,
          currentStep: _currentStep,
          onStepContinue: () {
            if (_validateCurrentStep()) {
              if (_currentStep < _totalSteps - 1) {
                setState(() => _currentStep++);
              } else {
                _navigateToRecap();
              }
            }
          },
          onStepCancel: () {
            final int minStep = isExistingAssujetti ? 2 : 0;
            if (_currentStep > minStep) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
          controlsBuilder: _buildStepControls,
          steps: _buildSteps(isDark), // Passer l'état sombre aux étapes
        ),
      ),
    );
  }

  List<Step> _buildSteps(bool isDark) {
    return [
      _stepItem("Identité", 0, isDark, [
        _buildTextField(_raisonSocialeController, "Nom / Raison Sociale *", Icons.business, isExistingAssujetti, isDark, errorFlag: _errRaisonSociale, onChanged: (v) {
          if (_errRaisonSociale) setState(() => _errRaisonSociale = false);
        }),
        _buildDropdown(selectedForme, listeFormes, "Forme Juridique *", Icons.gavel, isExistingAssujetti, isDark, errorFlag: _errForme, onChanged: (v) {
          setState(() {
            selectedForme = v;
            _errForme = false;
          });
        }),
        _buildTextField(_telephoneClientController, "Téléphone *", Icons.phone, isExistingAssujetti, isDark, errorFlag: _errTelephone, onChanged: (v) {
          if (_errTelephone) setState(() => _errTelephone = false);
        }),
        _buildTextField(_emailController, "Email", Icons.email, isExistingAssujetti, isDark),
        _buildTextField(_sigleController, "Sigle", Icons.short_text, isExistingAssujetti, isDark),
        _buildTextField(_numeroImpotController, "N° Impôt", Icons.description, isExistingAssujetti, isDark),
      ]),

      _stepItem("Adresse", 1, isDark, [
        _buildTextField(_villeController, "Ville *", Icons.location_city, isExistingAssujetti, isDark, errorFlag: _errVille, onChanged: (v) {
          if (_errVille) setState(() => _errVille = false);
        }),
        _buildTextField(_communeController, "Commune *", Icons.map, isExistingAssujetti, isDark, errorFlag: _errCommune, onChanged: (v) {
          if (_errCommune) setState(() => _errCommune = false);
        }),
        _buildTextField(_quartierController, "Quartier *", Icons.layers, isExistingAssujetti, isDark, errorFlag: _errQuartier, onChanged: (v) {
          if (_errQuartier) setState(() => _errQuartier = false);
        }),
        _buildTextField(_avenueController, "Avenue *", Icons.add_road, isExistingAssujetti, isDark, errorFlag: _errAvenue, onChanged: (v) {
          if (_errAvenue) setState(() => _errAvenue = false);
        }),
        _buildTextField(_numParcelleController, "N° Maison / Parcelle (Optionnel)", Icons.home, isExistingAssujetti, isDark),
      ]),

      _stepItem("Taxes", 2, isDark, [
        _buildTaxesListViewSelector(isDark),
      ]),

      _stepItem("Note", 3, isDark, [
        _buildTextField(_numAdminController, "N° Administratif *", Icons.tag, false, isDark, errorFlag: _errNumAdmin, onChanged: (v) {
          if (_errNumAdmin) setState(() => _errNumAdmin = false);
        }),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildTextField(_montantController, "Montant *", Icons.payments, false, isDark, keyboard: TextInputType.number, errorFlag: _errMontant, onChanged: (v) {
                if (_errMontant) setState(() => _errMontant = false);
              }),
            ),
            const SizedBox(width: 12),
            _buildMonnaieSwitch(isDark),
          ],
        ),
        _buildTextField(_montantLettreController, "Montant en lettres *", Icons.text_fields, false, isDark, maxLines: 2, errorFlag: _errMontantLettre, onChanged: (v) {
          if (_errMontantLettre) setState(() => _errMontantLettre = false);
        }),
        _buildDateField("Date d'émission", dateEmission, isDark, (d) => setState(() => dateEmission = d)),
        _buildTextField(_lieuController, "Lieu d'émission *", Icons.place, false, isDark, errorFlag: _errLieu, onChanged: (v) {
          if (_errLieu) setState(() => _errLieu = false);
        }),
        _buildTextField(_observationController, "Observations", Icons.note_add, false, isDark, maxLines: 2),
      ]),
    ];
  }

  Widget _buildTaxesListViewSelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 15, bottom: 8),
          child: Text(
            "Sélectionner l'acte / Nature de la taxe *",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: _errArticle ? AppColors.error : AppColors.primary
            ),
          ),
        ),

        if (_isLoadingTaxes)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 25),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else if (listeTaxes.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                "Aucun acte trouvé pour cet agent.",
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: listeTaxes.length,
            itemBuilder: (context, index) {
              final taxe = listeTaxes[index];
              final isSelected = selectedArticle == taxe['article'];
              return InkWell(
                onTap: () {
                  setState(() {
                    selectedArticle = taxe['article'];
                    selectedArticleLibelle = taxe['libelle'];
                    _errArticle = false;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.08)
                        : Theme.of(context).cardColor, // Fond adaptatif
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : (_errArticle
                          ? AppColors.error
                          : (isDark ? const Color(0xFF2D3748) : Colors.grey.shade300)),
                      width: isSelected || _errArticle ? 2.0 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: isSelected ? AppColors.primary : (_errArticle ? AppColors.error : Colors.grey),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              taxe['libelle'] ?? "",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? AppColors.primary
                                    : (isDark ? const Color(0xFFF8FAFC) : Colors.black87), // Texte adaptatif
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildTextField(
      TextEditingController ctrl,
      String label,
      IconData icon,
      bool readOnly,
      bool isDark, {
        TextInputType keyboard = TextInputType.text,
        int maxLines = 1,
        bool errorFlag = false,
        ValueChanged<String>? onChanged,
      }) {

    final fillBgColor = readOnly
        ? (isDark ? const Color(0xFF2D3748) : Colors.grey.shade100)
        : Theme.of(context).cardColor; // Fond adaptatif

    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: TextField(
        controller: ctrl,
        readOnly: readOnly,
        keyboardType: keyboard,
        maxLines: maxLines,
        onChanged: onChanged,
        style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: readOnly
                ? Colors.grey
                : (isDark ? Colors.white : Colors.black) // Texte adaptatif
        ),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: fillBgColor,
          prefixIcon: Icon(icon, color: readOnly ? Colors.grey : (errorFlag ? AppColors.error : AppColors.primary), size: 22),
          labelStyle: TextStyle(
            fontSize: 13,
            color: errorFlag ? AppColors.error : (isDark ? Colors.white70 : Colors.black), // Label adaptatif
            fontWeight: FontWeight.w600,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: errorFlag
                  ? AppColors.error
                  : (isDark ? const Color(0xFF2D3748) : Colors.grey.shade400), // Bordure adaptative
              width: errorFlag ? 1.8 : 1.0,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: errorFlag ? AppColors.error : AppColors.primary,
              width: 1.8,
            ),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }

  Widget _buildDropdown(
      String? val,
      List<String> items,
      String label,
      IconData icon,
      bool readOnly,
      bool isDark, {
        bool errorFlag = false,
        ValueChanged<String?>? onChanged,
      }) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: DropdownButtonFormField<String>(
        value: val,
        isExpanded: true,
        iconSize: 30,
        style: TextStyle(
            fontSize: 14,
            color: readOnly ? Colors.grey : (isDark ? Colors.white : Colors.black),
            fontWeight: FontWeight.w600
        ),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: readOnly
              ? (isDark ? const Color(0xFF2D3748) : Colors.grey.shade100)
              : Theme.of(context).cardColor,
          labelStyle: TextStyle(
            color: errorFlag ? AppColors.error : (isDark ? Colors.white70 : Colors.black),
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(icon, color: readOnly ? Colors.grey : (errorFlag ? AppColors.error : AppColors.primary), size: 22),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: errorFlag
                  ? AppColors.error
                  : (isDark ? const Color(0xFF2D3748) : Colors.grey.shade400),
              width: errorFlag ? 1.8 : 1.0,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: errorFlag ? AppColors.error : AppColors.primary,
              width: 1.8,
            ),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
        dropdownColor: Theme.of(context).cardColor, // Fond de la liste déroulante adaptatif
        items: readOnly
            ? null
            : items.map((s) => DropdownMenuItem(
            value: s,
            child: Text(
                s,
                style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white : Colors.black
                )
            )
        )).toList(),
        onChanged: readOnly ? null : onChanged,
      ),
    );
  }

  Widget _buildStepControls(context, details) {
    final int minStep = isExistingAssujetti ? 2 : 0;
    final bool isLastStep = _currentStep == _totalSteps - 1;

    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: Row(
        children: [
          if (_currentStep > minStep)
            Expanded(
              child: SizedBox(
                height: 55,
                child: OutlinedButton.icon(
                  onPressed: details.onStepCancel,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF2D3748)
                            : Colors.grey,
                        width: 1.5
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text(
                    "RETOUR",
                    style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
              ),
            ),
          if (_currentStep > minStep) const SizedBox(width: 15),
          Expanded(
            child: SizedBox(
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: details.onStepContinue,
                icon: Icon(
                  isLastStep ? Icons.assignment_turned_in_rounded : Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                label: Text(
                  isLastStep ? "VOIR RÉCAPITULATIF" : "SUIVANT",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBarWithProgress() {
    double progress = (_currentStep + 1) / _totalSteps;
    return PreferredSize(
      preferredSize: const Size.fromHeight(110),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(35), bottomRight: Radius.circular(35)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Text(
                "ÉTABLISSEMENT DE LA NOTE",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Étape ${_currentStep + 1} sur $_totalSteps",
                          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        const Text(
                          "DGRNK",
                          style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Step _stepItem(String title, int index, bool isDark, List<Widget> content) {
    return Step(
      isActive: _currentStep >= index,
      state: _currentStep > index ? StepState.complete : StepState.indexed,
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 10,
          color: _currentStep == index ? AppColors.primary : Colors.grey,
        ),
      ),
      content: DelayedAnimation(
        delay: 100,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor, // Fond de l'étape adaptatif
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                  color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
                  blurRadius: 12
              )
            ],
          ),
          child: Column(children: content),
        ),
      ),
    );
  }

  Widget _buildMonnaieSwitch(bool isDark) {
    return SizedBox(
      width: 120,
      child: Padding(
        padding: const EdgeInsets.only(top: 15),
        child: DropdownButtonFormField<String>(
          value: selectedMonnaie,
          style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.w600
          ),
          decoration: InputDecoration(
            labelText: "Devise *",
            filled: true,
            fillColor: Theme.of(context).cardColor,
            labelStyle: TextStyle(
              color: _errMonnaie ? AppColors.error : (isDark ? Colors.white70 : Colors.black),
              fontWeight: FontWeight.w600,
            ),
            prefixIcon: Icon(
              Icons.monetization_on_outlined,
              color: _errMonnaie ? AppColors.error : AppColors.primary,
              size: 20,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: _errMonnaie
                    ? AppColors.error
                    : (isDark ? const Color(0xFF2D3748) : Colors.grey.shade400),
                width: _errMonnaie ? 1.8 : 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: _errMonnaie ? AppColors.error : AppColors.primary,
                width: 1.8,
              ),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          ),
          dropdownColor: Theme.of(context).cardColor,
          items: ['FC', 'USD']
              .map((m) => DropdownMenuItem(
            value: m,
            child: Text(
                m,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black
                )
            ),
          ))
              .toList(),
          onChanged: (v) {
            setState(() {
              selectedMonnaie = v;
              _errMonnaie = false;
            });
          },
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime date, bool isDark, Function(DateTime) onPicked) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: InkWell(
        onTap: () async {
          final p = await showDatePicker(
            context: context,
            initialDate: date,
            firstDate: DateTime(2024),
            lastDate: DateTime(2030),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: AppColors.primary,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (p != null) onPicked(p);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: Theme.of(context).cardColor,
            labelStyle: TextStyle(
                color: isDark ? Colors.white70 : Colors.black,
                fontWeight: FontWeight.w600
            ),
            prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: isDark ? const Color(0xFF2D3748) : Colors.grey.shade400,
              ),
            ),
          ),
          child: Text(
            DateFormat('dd/MM/yyyy').format(date),
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black
            ),
          ),
        ),
      ),
    );
  }
}
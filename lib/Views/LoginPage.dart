import 'package:flutter/material.dart';
import '../Annimations/DelayedAnimations.dart';
import '../Colors/ColorsApps.dart';
import '../Components/FiscalLoader.dart';
import '../Services/auth_service.dart';
import 'VerificationCodePage.dart';

class LoginPhonePage extends StatefulWidget {
  const LoginPhonePage({super.key});

  @override
  State<LoginPhonePage> createState() => _LoginPhonePageState();
}

class _LoginPhonePageState extends State<LoginPhonePage> {
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode(); // Permet d'écouter l'activation du curseur
  bool _isLoading = false;
  bool _hasError = false;

  // Dégradé vert institutionnel (multicolor)
  final LinearGradient _greenGradient = const LinearGradient(
    colors: [
      AppColors.primary,   // Vert Forêt
      AppColors.secondary, // Vert Feuille
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _phoneFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _phoneFocusNode.removeListener(_onFocusChange);
    _phoneFocusNode.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {});
  }

  void _handleSendOtp() async {
    if (_phoneController.text.trim().isEmpty) {
      setState(() {
        _hasError = true;
      });

      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.error_outline_rounded, color: Colors.white, size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Veuillez saisir votre numéro de téléphone pour continuer.",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 10),
          behavior: SnackBarBehavior.floating,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          action: SnackBarAction(
            label: "Fermer",
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await AuthService.sendOtp(_phoneController.text);

    setState(() => _isLoading = false);

    if (result['responseCode'] == "00") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VerificationCodePage(phoneNumber: _phoneController.text),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['responseMessage'] ?? "Une erreur est survenue")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // 1. Vague supérieure gauche décorative
          Positioned(
            top: 0,
            left: 0,
            child: ClipPath(
              clipper: TopLeftWaveClipper(),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: screenHeight * 0.35,
                decoration: BoxDecoration(gradient: _greenGradient),
              ),
            ),
          ),

          // 2. Vague inférieure droite décorative
          Positioned(
            bottom: 0,
            right: 0,
            child: ClipPath(
              clipper: BottomRightWaveClipper(),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                height: screenHeight * 0.28,
                decoration: BoxDecoration(gradient: _greenGradient),
              ),
            ),
          ),

          // 3. Formulaire et contenu centralisé
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),

                      // Logo
                      DelayedAnimation(
                        delay: 500,
                        child: Center(
                          child: SizedBox(
                            height: 130,
                            child: Image.asset(
                              'assets/icons/app_icon.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Texte "Connexion" en vert
                      const DelayedAnimation(
                        delay: 800,
                        child: Text(
                          "Connexion",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 4),

                      // "Note de Débit" (Nom de l'application)
                      const DelayedAnimation(
                        delay: 1100,
                        child: Text(
                          "Note de Débit",
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: AppColors.black,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 35),

                      // Aide au format dynamique (Configuré en NOIR intense)
                      AnimatedOpacity(
                        opacity: _phoneFocusNode.hasFocus ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: _phoneFocusNode.hasFocus ? 25 : 0,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          child: const Text(
                            "Format requis : 243XXXXXXXXX (ex: 24385333246)",
                            style: TextStyle(
                              color: Colors.black, // Modifié en noir pur
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      // Zone de saisie dynamique
                      DelayedAnimation(
                        delay: 1400,
                        child: Container(
                          width: double.infinity,
                          height: 65,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: _hasError ? AppColors.error : Colors.transparent,
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _hasError
                                    ? AppColors.error.withOpacity(0.08)
                                    : Colors.black.withOpacity(0.04),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: TextField(
                              controller: _phoneController,
                              focusNode: _phoneFocusNode,
                              keyboardType: TextInputType.phone,
                              onChanged: (text) {
                                if (_hasError && text.isNotEmpty) {
                                  setState(() {
                                    _hasError = false;
                                  });
                                }
                              },
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: const InputDecoration(
                                icon: Icon(Icons.phone_iphone_rounded, color: AppColors.textSecondary, size: 22),
                                hintText: "Numéro de téléphone",
                                hintStyle: TextStyle(
                                  color: Colors.black, // Modifié en noir pour correspondre à votre demande
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600, // Légèrement plus marqué pour une excellente visibilité
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Bouton d'action "Envoyer"
                      _isLoading
                          ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: FiscalLoader(message: "Connexion au serveur..."),
                      )
                          : DelayedAnimation(
                        delay: 1700,
                        child: Container(
                          width: double.infinity,
                          height: 58,
                          decoration: BoxDecoration(
                            gradient: _greenGradient,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: _handleSendOtp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            icon: const Icon(Icons.send, color: Colors.white, size: 20),
                            label: const Text(
                              "Envoyer",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Clipper de la vague supérieure gauche
class TopLeftWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height);

    path.cubicTo(
      size.width * 0.15,
      size.height * 0.85,
      size.width * 0.25,
      size.height * 0.5,
      size.width * 0.6,
      size.height * 0.35,
    );

    path.cubicTo(
      size.width * 0.8,
      size.height * 0.25,
      size.width * 0.9,
      size.height * 0.1,
      size.width,
      0,
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Clipper de la vague inférieure droite
class BottomRightWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.cubicTo(
      size.width * 0.15,
      size.height * 0.95,
      size.width * 0.25,
      size.height * 0.78,
      size.width * 0.5,
      size.height * 0.65,
    );

    path.cubicTo(
      size.width * 0.75,
      size.height * 0.52,
      size.width * 0.9,
      size.height * 0.25,
      size.width,
      0,
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
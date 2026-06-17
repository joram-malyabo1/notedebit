import 'package:flutter/material.dart';
import '../Annimations/DelayedAnimations.dart';
import '../Colors/ColorsApps.dart';
import '../Services/auth_service.dart';
import '../Views/DashBoard.dart';
import '../Components/FiscalLoader.dart';

class VerificationCodePage extends StatefulWidget {
  final String phoneNumber;
  const VerificationCodePage({super.key, required this.phoneNumber});

  @override
  State<VerificationCodePage> createState() => _VerificationCodePageState();
}

class _VerificationCodePageState extends State<VerificationCodePage> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  bool _isLoading = false;

  void _verifyCode() async {
    String otp = _controllers.map((c) => c.text).join();
    if (otp.length < 4) return;

    setState(() => _isLoading = true);
    final result = await AuthService.verifyOtp(widget.phoneNumber, otp);
    setState(() => _isLoading = false);

    if (result['responseCode'] == "00") {
      final userData = result['data'];

      // ✅ Filtrage par rôle (Seul Agent service assiette est autorisé)
      if (userData['role'] != "Agent service assiette") {
        _handleDelete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Vous ne pouvez pas utiliser cette application."),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardNoteDebutPage(
            agentNom: userData['nom'],
            agentRole: userData['role'],
            agentTelephone: userData['telephone'],
            centrePerception: "DGRNK - Nord Kivu",
            serviceTaxes: userData['serviceTaxes'] ?? {}, // ✅ Transmission des taxes récupérées
          ),
        ),
            (route) => false,
      );
    } else {
      _handleDelete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['responseMessage'] ?? "Code incorrect"), backgroundColor: Colors.red),
      );
    }
  }

  void _handleDelete() {
    for (int i = _controllers.length - 1; i >= 0; i--) {
      if (_controllers[i].text.isNotEmpty) {
        _controllers[i].clear();
        _focusNodes[i].requestFocus();
        return;
      }
    }
    _focusNodes[0].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: AppColors.primary)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              const DelayedAnimation(delay: 500, child: Text("Vérification SMS", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary))),
              const SizedBox(height: 10),
              Text("Code envoyé au ${widget.phoneNumber}", textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 50),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (index) => _buildCodeBox(index)),
              ),

              const SizedBox(height: 20),

              if (!_isLoading)
                DelayedAnimation(
                  delay: 1200,
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent, width: 1.2),
                        backgroundColor: Colors.redAccent.withOpacity(0.05),
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        foregroundColor: Colors.redAccent,
                      ),
                      onPressed: _handleDelete,
                      icon: const Icon(Icons.backspace_rounded, color: Colors.redAccent, size: 22),
                      label: const Text(
                        "EFFACER LE CHIFFRE",
                        style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900, letterSpacing: 1.1, fontSize: 13),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 60),

              if (_isLoading)
                const DelayedAnimation(
                  delay: 200,
                  child: FiscalLoader(message: "Vérification du code..."),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodeBox(int index) {
    return Container(
      width: 60, height: 75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _focusNodes[index].hasFocus ? AppColors.primary : Colors.grey.shade300, width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        autofocus: index == 0,
        showCursor: false,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: AppColors.primary),
        decoration: const InputDecoration(counterText: "", border: InputBorder.none),
        onChanged: (value) {
          if (value.length == 1) {
            if (index < 3) {
              _focusNodes[index + 1].requestFocus();
            } else {
              _focusNodes[index].unfocus();
              _verifyCode();
            }
          }
        },
      ),
    );
  }
}
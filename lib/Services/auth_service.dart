import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../Constants/Constants.dart';

class AuthService {
  static String dynamicToken = "";

  // Fonction pour nettoyer l'URL (évite les doubles slashes //)
  static String _getCleanUrl(String endpoint) {
    String base = AppConstants.baseUrl.trim();
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    String end = endpoint.trim();
    if (!end.startsWith('/')) end = '/$end';
    return "$base$end";
  }

  // 1. SERVICE ENVOI OTP
  static Future<Map<String, dynamic>> sendOtp(String phone) async {
    final url = Uri.parse(_getCleanUrl(AppConstants.endpointSendOtp));
    final cleanPhone = phone.trim();

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "token": AppConstants.apiToken.trim(),
        },
        body: jsonEncode({"telephoneEmail": cleanPhone}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"responseCode": "99", "responseMessage": "Erreur réseau: $e"};
    }
  }

  static Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    final url = Uri.parse(_getCleanUrl(AppConstants.endpointVerifyOtp));
    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "token": AppConstants.apiToken, // Token de l'AppConstants pour l'auth
        },
        body: jsonEncode({
          "telephoneEmail": phone.trim(),
          "otp": otp.trim(),
        }),
      );

      var result = jsonDecode(response.body);

      // ✅ Si réussi, on enregistre le OTP comme notre nouveau Dynamic Token
      if (result['responseCode'] == "00") {
        dynamicToken = otp.trim();
      }

      return result;
    } catch (e) {
      return {"responseCode": "99", "responseMessage": "Erreur réseau: $e"};
    }
  }

  // 3. SERVICE POSTER NOTE DE DÉBIT (FINAL)
  static Future<Map<String, dynamic>> postNoteDebit(Map<String, dynamic> data) async {
    final url = Uri.parse(_getCleanUrl('/note-debit'));

    // --- CONSTRUCTION DU BODY EXACT SELON TON EXEMPLE ---
    final Map<String, dynamic> requestBody = {
      "numeroAdministratif": data['numeroAdministratif'],
      "montant": data['montant'],
      "monnaie": data['monnaie'],
      "montantEnLettre": data['montantEnLettre'],
      "date": data['date'] is DateTime
          ? DateFormat('yyyy-MM-dd').format(data['date'])
          : data['date'],
      "lieu": data['lieu'],
      "observation": data['observation'],
      "service": data['service'],
      "article": data['article'],
      "nif": data['nif'], // Sera null si non renseigné
      "nomRaisonSociale": data['nomRaisonSociale'],
      "telephone": data['telephone'], // Téléphone Assujetti
      "email": data['email'],
      "formeJuridique": data['formeJuridique'],
      "sigle": data['sigle'],
      "numeroImpot": data['numeroImpot'],
      "rccm": data['rccm'],
      "ville": data['ville'],
      "commune": data['commune'],
      "quartier": data['quartier'],
      "avenue": data['avenue'],
      "numero": data['numero'], // Numéro parcelle
      "telephoneAgent": data['agentPhone'] // Téléphone Agent
    };

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          // ✅ UTILISATION DES DONNÉES DYNAMIQUES
          "telephone": data['agentPhone'],
          "token": dynamicToken, // Le code OTP récupéré lors du login
        },
        body: jsonEncode(requestBody),
      );

      print("POST STATUS: ${response.statusCode}");
      print("POST RESPONSE: ${response.body}");

      return jsonDecode(response.body);
    } catch (e) {
      return {"responseCode": "99", "responseMessage": "Erreur réseau: $e"};
    }
  }

  // 5. SERVICE RÉCUPÉRER LES NOTES DE DÉBIT (GET)
  static Future<Map<String, dynamic>> fetchNotesDebit(String agentPhone) async {
    final url = Uri.parse(_getCleanUrl('/note-debit'));

    print("--- DEBUT DIAGNOSTIC GET ---");
    print("URL appelée : $url");
    print("Headers envoyés : ${{
      "Content-Type": "application/json",
      "telephone": agentPhone.trim(),
      "token": dynamicToken,
    }}");

    try {
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "telephone": agentPhone.trim(),
          "token": dynamicToken,
        },
      );

      print("Code HTTP du serveur : ${response.statusCode}");
      print("Réponse brute du serveur : ${response.body}");
      print("--- FIN DIAGNOSTIC GET ---");

      final decoded = jsonDecode(response.body);

      // Sécurité au cas où le serveur renvoie directement une liste [] au lieu d'un Map {}
      if (decoded is List) {
        return {
          "responseCode": "00",
          "data": decoded
        };
      }

      return decoded;
    } catch (e) {
      print("Erreur détectée lors du GET : $e");
      return {"responseCode": "99", "responseMessage": "Erreur réseau: $e", "data": []};
    }
  }



  // 4. SERVICE RECHERCHE ASSUJETTI (Mis à jour avec Token Dynamique)
  static Future<Map<String, dynamic>> searchAssujetti(String query, String agentPhone) async {
    String domain = "devserv-dgrnk.allsolutionsets.com";
    String path = "/repertoire-assujettis/rechercher-assujetti";
    final url = Uri.https(domain, path, {'nom': query});

    try {
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "telephone": agentPhone,
          "token": dynamicToken, // ✅ UTILISATION DU TOKEN DYNAMIQUE ICI
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Erreur réseau: $e"};
    }
  }

  // 6. SERVICE RÉCUPÉRER LES ACTES PAR AGENT (GET)
  static Future<Map<String, dynamic>> fetchActes(String agentPhone) async {
    final url = Uri.parse(_getCleanUrl('/repertoire-secteurs/actes-par-agent'));

    try {
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "telephone": agentPhone,
          "token": dynamicToken, // Utilise le token dynamique (OTP)
        },
      );

      print("FETCH ACTES STATUS: ${response.statusCode}");
      return jsonDecode(response.body);
    } catch (e) {
      return {"responseCode": "99", "responseMessage": "Erreur réseau: $e", "data": []};
    }
  }



}
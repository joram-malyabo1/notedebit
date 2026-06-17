class NoteDebit {
  // Information de la note
  final String? numero;
  final double montant;
  final String monnaie;
  final String montantLettre;
  final DateTime dateEmission;
  final String lieu;
  final String observation;

  // Service & Taxe
  final String serviceAgent;
  final String articleTaxe;

  // Assujetti (Contribuable)
  final String nif;
  final String nomRaisonSociale;
  final String telephone;
  final String email;
  final String formeJuridique;
  final String sigle;
  final String numeroImpot;
  final String rccm;
  final String ville;
  final String commune;
  final String quartier;
  final String avenue;
  final String numeroAdresse;

  // Agent
  final String agentTelephone;

  NoteDebit({
    this.numero,
    required this.montant,
    required this.monnaie,
    required this.montantLettre,
    required this.dateEmission,
    required this.lieu,
    required this.observation,
    required this.serviceAgent,
    required this.articleTaxe,
    required this.nif,
    required this.nomRaisonSociale,
    required this.telephone,
    required this.email,
    required this.formeJuridique,
    required this.sigle,
    required this.numeroImpot,
    required this.rccm,
    required this.ville,
    required this.commune,
    required this.quartier,
    required this.avenue,
    required this.numeroAdresse,
    required this.agentTelephone,
  });

  // Pour envoyer les données à l'API plus tard
  Map<String, dynamic> toJson() {
    return {
      "montant": montant,
      "monnaie": monnaie,
      "montantLettre": montantLettre,
      "date": dateEmission.toIso8601String(),
      "lieu": lieu,
      "observation": observation,
      "service": serviceAgent,
      "article": articleTaxe,
      "nif": nif,
      "agentPhone": agentTelephone,
      // ... ajoute le reste des champs ici
    };
  }
}
// lib/Views/ListeNotesPage.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../Colors/ColorsApps.dart';
import '../Services/auth_service.dart';
import '../Annimations/DelayedAnimations.dart';

class ListeNotesPage extends StatefulWidget {
  final String agentTelephone;
  const ListeNotesPage({Key? key, required this.agentTelephone}) : super(key: key);

  @override
  State<ListeNotesPage> createState() => _ListeNotesPageState();
}

class _ListeNotesPageState extends State<ListeNotesPage> {
  late Future<Map<String, dynamic>> _notesFuture;

  // Détecter si le mode sombre est actif via le BuildContext
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    _notesFuture = AuthService.fetchNotesDebit(widget.agentTelephone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Fond adaptatif
      appBar: AppBar(
        title: const Text("RAPPORT GLOBAL", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          setState(() {
            _notesFuture = AuthService.fetchNotesDebit(widget.agentTelephone);
          });
        },
        child: FutureBuilder<Map<String, dynamic>>(
          future: _notesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            if (!snapshot.hasData || snapshot.data!['data'] == null || snapshot.data!['data'].isEmpty) {
              return _buildEmptyState();
            }

            final List<dynamic> notes = snapshot.data!['data'];

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              physics: const BouncingScrollPhysics(),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return _buildNoteCard(note, index);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildNoteCard(dynamic note, int index) {
    String dateFormatted = "-";
    try {
      if (note['date'] != null) {
        DateTime dt = DateTime.parse(note['date']);
        dateFormatted = DateFormat('dd/MM/yyyy HH:mm').format(dt);
      }
    } catch (_) {}

    final bool isUSD = note['monnaie'] == "USD";

    return DelayedAnimation(
      delay: index * 100,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor, // Fond adaptatif
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: _isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 3)
            )
          ],
          border: Border.all(
              color: _isDark ? const Color(0xFF2D3748) : Colors.grey.shade100,
              width: 1
          ),
        ),
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: _isDark ? Colors.white70 : Colors.black54,
          collapsedIconColor: _isDark ? Colors.white54 : Colors.black54,
          leading: CircleAvatar(
            // Opacité douce en mode sombre pour ne pas éblouir
            backgroundColor: isUSD
                ? (Colors.green.withOpacity(_isDark ? 0.15 : 0.08))
                : (Colors.blue.withOpacity(_isDark ? 0.15 : 0.08)),
            child: Icon(
                Icons.receipt_long,
                color: isUSD ? Colors.green : Colors.blue,
                size: 20
            ),
          ),
          title: Text(
            note['nom_raison_sociale'] ?? "Inconnu",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: _isDark ? const Color(0xFFF8FAFC) : Colors.black87 // Texte adaptatif
            ),
          ),
          subtitle: Text(
            "$dateFormatted • N° ${note['numero_administratif'] ?? '-'}",
            style: TextStyle(
                fontSize: 10,
                color: _isDark ? const Color(0xFF94A3B8) : Colors.grey,
                fontWeight: FontWeight.w500
            ),
          ),
          trailing: Text(
            "${note['montant'] ?? '0'} ${note['monnaie'] ?? ''}",
            style: TextStyle(
                fontWeight: FontWeight.w900,
                color: _isDark ? AppColors.secondary : AppColors.primary, // Vert adaptatif
                fontSize: 13
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                      height: 15,
                      thickness: 0.5,
                      color: _isDark ? const Color(0xFF2D3748) : Colors.grey.shade300
                  ),
                  _detailRow("Article / Acte", note['libelle'] ?? note['article'] ?? "-"),
                  _detailRow("Service", note['entite'] ?? "-"),
                  _detailRow("Localisation", "${note['ville'] ?? ''}, ${note['commune'] ?? ''}"),
                  _detailRow("Observation", note['observation'] ?? "-"),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              "$label :",
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _isDark ? AppColors.secondary : AppColors.primary, // Vert de valeur adaptatif
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: DelayedAnimation(
        delay: 200,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                Icons.folder_open_rounded,
                size: 80,
                color: _isDark ? const Color(0xFF2D3748) : Colors.grey.shade300
            ),
            const SizedBox(height: 15),
            Text(
              "Aucune note enregistrée",
              style: TextStyle(
                  color: _isDark ? const Color(0xFF94A3B8) : Colors.grey,
                  fontSize: 13,
                  fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
      ),
    );
  }

}
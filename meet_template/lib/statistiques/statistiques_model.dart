import '/flutter_flow/flutter_flow_util.dart';
import 'statistiques_widget.dart' show StatistiquesWidget;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StatistiquesModel extends FlutterFlowModel<StatistiquesWidget> {
  // Dropdown période
  String? dropDownValue;

  // État chargement
  bool isLoading = false;
  String? errorMessage;

  // Données statistiques
  int totalMeets = 0;
  int totalParticipants = 0;
  int meetsActifs = 0;
  int meetsPasses = 0;
  int meetsAnnules = 0;
  List<int> meetsParJour = [0, 0, 0, 0, 0, 0, 0];
  List<Map<String, dynamic>> topMeets = [];

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}

  // ── CHARGER TOUTES LES STATS DEPUIS FIRESTORE ──────────────────────
  Future<void> chargerStatistiques(String periode) async {
    isLoading = true;
    errorMessage = null;

    try {
      // 1. Lire tous les meets
      final meetSnap =
          await FirebaseFirestore.instance.collection('meet').get();
      final tousLesMeets = meetSnap.docs;

      totalMeets = tousLesMeets.length;

      // Filtrer selon la période choisie
      final maintenant = DateTime.now();
      final meetsFiltres = tousLesMeets.where((doc) {
        final data = doc.data();
        final ts = data['date'];
        if (ts == null) return true; // si pas de date, on inclut
        DateTime dateMeet;
        if (ts is Timestamp) {
          dateMeet = ts.toDate();
        } else {
          return true;
        }
        switch (periode) {
          case 'aujourd\'hui':
            return dateMeet.year == maintenant.year &&
                dateMeet.month == maintenant.month &&
                dateMeet.day == maintenant.day;
          case 'semaine':
            final debutSemaine =
                maintenant.subtract(Duration(days: maintenant.weekday - 1));
            return dateMeet.isAfter(debutSemaine.subtract(const Duration(days: 1)));
          case 'mois':
            return dateMeet.year == maintenant.year &&
                dateMeet.month == maintenant.month;
          case 'annee':
            return dateMeet.year == maintenant.year;
          default:
            return true;
        }
      }).toList();

      // 2. Compter statuts
      meetsActifs = meetsFiltres
          .where((d) => (d.data()['statut'] ?? '').toString().toLowerCase() == 'actif')
          .length;
      meetsPasses = meetsFiltres
          .where((d) => (d.data()['statut'] ?? '').toString().toLowerCase() == 'passé' ||
              (d.data()['statut'] ?? '').toString().toLowerCase() == 'passe')
          .length;
      meetsAnnules = meetsFiltres
          .where((d) => (d.data()['statut'] ?? '').toString().toLowerCase() == 'annulé' ||
              (d.data()['statut'] ?? '').toString().toLowerCase() == 'annule')
          .length;

      // 3. Meets par jour de la semaine (Lun→Dim)
      final debutSemaine =
          maintenant.subtract(Duration(days: maintenant.weekday - 1));
      meetsParJour = List.filled(7, 0);
      for (final doc in tousLesMeets) {
        final ts = doc.data()['date'];
        if (ts is Timestamp) {
          final d = ts.toDate();
          for (int j = 0; j < 7; j++) {
            final jour = debutSemaine.add(Duration(days: j));
            if (d.year == jour.year &&
                d.month == jour.month &&
                d.day == jour.day) {
              meetsParJour[j]++;
            }
          }
        }
      }

      // 4. Lire tous les participants
      final partSnap =
          await FirebaseFirestore.instance.collection('participant').get();
      totalParticipants = partSnap.docs.length;

      // 5. Top 3 meets (ceux qui ont le plus de participants)
      //    On suppose un champ 'nbParticipants' dans chaque meet
      //    OU on compte depuis la collection participant si tu as un champ meetId
      final meetsAvecNb = meetsFiltres.map((doc) {
        final data = doc.data();
        return {
          'titre': data['titre'] ?? data['nom'] ?? 'Sans titre',
          'participants': data['nbParticipants'] ?? 0,
          'duree': data['duree'] ?? 0,
          'statut': data['statut'] ?? '',
        };
      }).toList();

      // Trier par nombre de participants décroissant
      meetsAvecNb.sort((a, b) =>
          (b['participants'] as int).compareTo(a['participants'] as int));

      topMeets = meetsAvecNb.take(3).toList();
    } catch (e) {
      errorMessage = 'Erreur Firestore : $e';
    }

    isLoading = false;
  }

  // Calculs pourcentages pour les pastilles
  double get pctActifs =>
      totalMeets == 0 ? 0 : (meetsActifs / totalMeets) * 100;
  double get pctPasses =>
      totalMeets == 0 ? 0 : (meetsPasses / totalMeets) * 100;
  double get pctAnnules =>
      totalMeets == 0 ? 0 : (meetsAnnules / totalMeets) * 100;

  // Valeur max pour normaliser les barres
  int get maxParJour =>
      meetsParJour.isEmpty ? 1 : meetsParJour.reduce((a, b) => a > b ? a : b);
}
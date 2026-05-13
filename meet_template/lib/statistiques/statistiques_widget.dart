import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'statistiques_model.dart';
export 'statistiques_model.dart';

class StatistiquesWidget extends StatefulWidget {
  const StatistiquesWidget({super.key});

  static String routeName = 'statistiques';
  static String routePath = '/statistiques';

  @override
  State<StatistiquesWidget> createState() => _StatistiquesWidgetState();
}

class _StatistiquesWidgetState extends State<StatistiquesWidget> {
  late StatistiquesModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final List<String> _jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => StatistiquesModel());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _charger('semaine');
    });
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _charger(String periode) async {
    await _model.chargerStatistiques(periode);
    safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          top: true,
          child: Column(
            children: [

              // ── HEADER ──────────────────────────────────────────────
              Container(
                width: double.infinity,
                height: 72,
                color: const Color(0xFF1E2A3A),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Statistiques  Meet & Participants',
                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                            font: GoogleFonts.inter(),
                            color: Colors.white,
                            fontSize: 17,
                            letterSpacing: 0,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: () => _charger(_model.dropDownValue ?? 'semaine'),
                    ),
                  ],
                ),
              ),

              // ── SÉLECTEUR PÉRIODE ────────────────────────────────────
              Container(
                width: double.infinity,
                color: FlutterFlowTheme.of(context).secondaryBackground,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: FlutterFlowDropDown<String>(
                  controller: _model.dropDownValueController ??=
                      FormFieldController<String>('semaine'),
                  options: const [
                    'aujourd\'hui',
                    'semaine',
                    'mois',
                    'annee'
                  ],
                  optionLabels: const [
                    'Aujourd\'hui',
                    'Semaine',
                    'Mois',
                    'Année'
                  ],
                  onChanged: (val) {
                    safeSetState(() => _model.dropDownValue = val);
                    if (val != null) _charger(val);
                  },
                  width: double.infinity,
                  height: 44,
                  textStyle: FlutterFlowTheme.of(context).bodyMedium.override(
                        font: GoogleFonts.inter(),
                        letterSpacing: 0,
                      ),
                  hintText: 'Choisir une période',
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: FlutterFlowTheme.of(context).secondaryText,
                    size: 24,
                  ),
                  fillColor: FlutterFlowTheme.of(context).secondaryBackground,
                  elevation: 2,
                  borderColor: Colors.transparent,
                  borderWidth: 0,
                  borderRadius: 8,
                  margin: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 0),
                  hidesUnderline: true,
                  isOverButton: false,
                  isSearchable: false,
                  isMultiSelect: false,
                ),
              ),

              // ── CORPS ────────────────────────────────────────────────
              Expanded(
                child: _model.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _model.errorMessage != null
                        ? _erreurWidget()
                        : RefreshIndicator(
                            onRefresh: () async =>
                                _charger(_model.dropDownValue ?? 'semaine'),
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _kpiGrid(),
                                  const SizedBox(height: 16),
                                  _sectionCard(
                                    titre: 'Meets par jour (semaine en cours)',
                                    child: _barChart(),
                                  ),
                                  const SizedBox(height: 16),
                                  _sectionCard(
                                    titre: 'Statut des meets',
                                    child: _statutRow(),
                                  ),
                                  const SizedBox(height: 16),
                                  _sectionCard(
                                    titre: 'Top meets (+ participants)',
                                    child: _topMeetsList(),
                                  ),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── ERREUR ────────────────────────────────────────────────────────
  Widget _erreurWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            _model.errorMessage!,
            style: FlutterFlowTheme.of(context).bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _charger(_model.dropDownValue ?? 'semaine'),
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  // ── GRILLE 4 CARTES KPI ───────────────────────────────────────────
  Widget _kpiGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _kpiCard(
          icon: Icons.calendar_month,
          bgIcone: const Color(0xFFE3F2FD),
          couleurIcone: const Color(0xFF1565C0),
          valeur: '${_model.totalMeets}',
          label: 'Total meets',
        ),
        _kpiCard(
          icon: Icons.people,
          bgIcone: const Color(0xFFE8F5E9),
          couleurIcone: const Color(0xFF2E7D32),
          valeur: '${_model.totalParticipants}',
          label: 'Participants',
        ),
        _kpiCard(
          icon: Icons.check_circle_outline,
          bgIcone: const Color(0xFFFFF3E0),
          couleurIcone: const Color(0xFFE65100),
          valeur: '${_model.meetsActifs}',
          label: 'Meets actifs',
        ),
        _kpiCard(
          icon: Icons.cancel_outlined,
          bgIcone: const Color(0xFFFCE4EC),
          couleurIcone: const Color(0xFFC62828),
          valeur: '${_model.meetsAnnules}',
          label: 'Annulés',
        ),
      ],
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required Color bgIcone,
    required Color couleurIcone,
    required String valeur,
    required String label,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: bgIcone,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: couleurIcone, size: 18),
          ),
          const Spacer(),
          Text(
            valeur,
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  font: GoogleFonts.inter(fontWeight: FontWeight.w700),
                  fontSize: 22,
                  letterSpacing: 0,
                ),
          ),
          Text(
            label,
            style: FlutterFlowTheme.of(context).bodySmall.override(
                  font: GoogleFonts.inter(),
                  color: FlutterFlowTheme.of(context).secondaryText,
                  fontSize: 11,
                  letterSpacing: 0,
                ),
          ),
        ],
      ),
    );
  }

  // ── SECTION CARD ──────────────────────────────────────────────────
  Widget _sectionCard({required String titre, required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  font: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  fontSize: 14,
                  letterSpacing: 0,
                ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  // ── GRAPHIQUE BARRES ──────────────────────────────────────────────
  Widget _barChart() {
    final maxVal = _model.maxParJour == 0 ? 1 : _model.maxParJour;

    return SizedBox(
      height: 110,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          final val = _model.meetsParJour[i];
          final hauteur = val == 0 ? 4.0 : (val / maxVal) * 72.0;
          final estMax = val == _model.maxParJour && val > 0;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '$val',
                    style: FlutterFlowTheme.of(context).bodySmall.override(
                          font: GoogleFonts.inter(),
                          fontSize: 9,
                          letterSpacing: 0,
                        ),
                  ),
                  const SizedBox(height: 3),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: hauteur,
                    decoration: BoxDecoration(
                      color: estMax
                          ? const Color(0xFF1AB5C4)
                          : const Color(0xFFB2DFDB),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _jours[i],
                    style: FlutterFlowTheme.of(context).bodySmall.override(
                          font: GoogleFonts.inter(),
                          fontSize: 9,
                          color: FlutterFlowTheme.of(context).secondaryText,
                          letterSpacing: 0,
                        ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── STATUT PASTILLES ──────────────────────────────────────────────
  Widget _statutRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _pastille(
          couleur: const Color(0xFF1AB5C4),
          label: 'Actifs',
          valeur: _model.meetsActifs,
          pct: _model.pctActifs,
        ),
        _pastille(
          couleur: const Color(0xFFF5A623),
          label: 'Passés',
          valeur: _model.meetsPasses,
          pct: _model.pctPasses,
        ),
        _pastille(
          couleur: const Color(0xFFEF4444),
          label: 'Annulés',
          valeur: _model.meetsAnnules,
          pct: _model.pctAnnules,
        ),
      ],
    );
  }

  Widget _pastille({
    required Color couleur,
    required String label,
    required int valeur,
    required double pct,
  }) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: couleur.withOpacity(0.12),
            shape: BoxShape.circle,
            border: Border.all(color: couleur, width: 2.5),
          ),
          child: Center(
            child: Text(
              '$valeur',
              style: TextStyle(
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w700,
                color: couleur,
                fontSize: 17,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: FlutterFlowTheme.of(context).bodySmall.override(
                font: GoogleFonts.inter(),
                fontSize: 11,
                letterSpacing: 0,
              ),
        ),
        Text(
          '${pct.toStringAsFixed(0)}%',
          style: TextStyle(
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w700,
            color: couleur,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ── TOP MEETS ─────────────────────────────────────────────────────
  Widget _topMeetsList() {
    if (_model.topMeets.isEmpty) {
      return Center(
        child: Text(
          'Aucun meet disponible',
          style: FlutterFlowTheme.of(context).bodySmall,
        ),
      );
    }

    return Column(
      children: _model.topMeets.asMap().entries.map((entry) {
        final i = entry.key;
        final meet = entry.value;
        final statut = (meet['statut'] ?? '').toString();
        final estActif = statut.toLowerCase() == 'actif';

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).primaryBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '#${i + 1}',
                  style: TextStyle(
                    fontFamily: GoogleFonts.inter().fontFamily,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meet['titre'] ?? '',
                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                            font: GoogleFonts.inter(fontWeight: FontWeight.w600),
                            fontSize: 13,
                            letterSpacing: 0,
                          ),
                    ),
                    Text(
                      '${meet['participants']} participants · ${meet['duree']}h',
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            font: GoogleFonts.inter(),
                            color: FlutterFlowTheme.of(context).secondaryText,
                            fontSize: 11,
                            letterSpacing: 0,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: estActif
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statut,
                  style: TextStyle(
                    fontFamily: GoogleFonts.inter().fontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    color: estActif
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFE65100),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
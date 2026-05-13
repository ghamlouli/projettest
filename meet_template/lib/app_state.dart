import 'package:flutter/material.dart';
import '/backend/backend.dart';
import '/backend/api_requests/api_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'flutter_flow/flutter_flow_util.dart';

class FFAppState extends ChangeNotifier {
  static FFAppState _instance = FFAppState._internal();

  factory FFAppState() {
    return _instance;
  }

  FFAppState._internal();

  static void reset() {
    _instance = FFAppState._internal();
  }

  Future initializePersistedState() async {}

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  DateTime? _datedebut;
  DateTime? get datedebut => _datedebut;
  set datedebut(DateTime? value) {
    _datedebut = value;
  }

  DateTime? _datefin;
  DateTime? get datefin => _datefin;
  set datefin(DateTime? value) {
    _datefin = value;
  }

  String _meetTab = 'tous';
  String get meetTab => _meetTab;
  set meetTab(String value) {
    _meetTab = value;
  }

  String _roleSelectionne = 'tous';
  String get roleSelectionne => _roleSelectionne;
  set roleSelectionne(String value) {
    _roleSelectionne = value;
  }

  String _searchText = '\" \"';
  String get searchText => _searchText;
  set searchText(String value) {
    _searchText = value;
  }

  List<DocumentReference> _participantsSelectionnes = [];
  List<DocumentReference> get participantsSelectionnes =>
      _participantsSelectionnes;
  set participantsSelectionnes(List<DocumentReference> value) {
    _participantsSelectionnes = value;
  }

  void addToParticipantsSelectionnes(DocumentReference value) {
    participantsSelectionnes.add(value);
  }

  void removeFromParticipantsSelectionnes(DocumentReference value) {
    participantsSelectionnes.remove(value);
  }

  void removeAtIndexFromParticipantsSelectionnes(int index) {
    participantsSelectionnes.removeAt(index);
  }

  void updateParticipantsSelectionnesAtIndex(
    int index,
    DocumentReference Function(DocumentReference) updateFn,
  ) {
    participantsSelectionnes[index] =
        updateFn(_participantsSelectionnes[index]);
  }

  void insertAtIndexInParticipantsSelectionnes(
      int index, DocumentReference value) {
    participantsSelectionnes.insert(index, value);
  }
}

import 'package:flutter/material.dart';
import 'defines.dart';

class GameProvider extends ChangeNotifier {
  List<PlayerData> players = [];
  List<TeamData> teams = [];
  GameSettings? _settings;
  int currentPlayer = 0;

  GameSettings? get settings => _settings;

  void setSettings(GameSettings newSettings) {
    _settings = newSettings;
    notifyListeners(); // уведомляем всех слушателей
  }

  void addPlayer(PlayerData player) {
    players.add(player);
    notifyListeners();
  }

  void addTeam(TeamData team) {
    teams.add(team);
    notifyListeners();
  }

  void clearAll() {
    currentPlayer = 0;
    players.clear();
    teams.clear();
    _settings = null;
    notifyListeners();
  }
}

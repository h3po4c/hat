class PlayerData {
  final int id;
  final String name;
  final List<String> words;
  int attr;

  PlayerData({
    required this.id,
    required this.name,
    required this.words,
    this.attr = 0,
  });

  int get wordsCount => words.length;
}

class TeamData {
  final int teamId;
  final String teamName;
  Set<PlayerData> playersData = {};
  int score;

  TeamData({
    required this.teamId,
    required this.teamName,
    Set<PlayerData>? players,
    this.score = 0,
  }) : playersData = players ?? {};

  int get currentScore => score;

  void addPlayer(PlayerData player) {
    playersData.add(player);
  }

  void deletePlayer(PlayerData player) {
    playersData.remove(player);
  }

  void setScore(int score) {
    this.score = score;
  }

  void addScore(int score) {
    this.score += score;
  }
}

class GameSettings {
  final int numberOfPlayers;
  final int numberOfTeams;
  final int numberOfWordsPerPlayer;
  final int timer1round, timer2round, timer3round;
  

  GameSettings({
    required this.numberOfPlayers,
    required this.numberOfTeams,
    required this.numberOfWordsPerPlayer,
    required this.timer1round,
    required this.timer2round,
    required this.timer3round
  });
}

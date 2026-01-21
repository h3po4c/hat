enum SkipSetting {
  disabled,
  oneSkip,
  unimitted,
}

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
  int currentLeadingPlayer = 0;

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

  List<String> getAllWords() {
    List<String> outBuffer = [];
    for (PlayerData person in playersData) {
      for (String word in person.words) {
        outBuffer.add(word);
      }
    }
    return outBuffer;
  }
}

class GameSettings {
  final int numberOfPlayers;
  final int numberOfTeams;
  final int numberOfWordsPerPlayer;
  final int timer1round, timer2round, timer3round;
  Map<String, int> words = {};
  int round = 1;
  int currentLeadingTeam = 0;
  bool startFlag = true;
  SkipSetting skipConfig;

  GameSettings({
    required this.numberOfPlayers,
    required this.numberOfTeams,
    required this.numberOfWordsPerPlayer,
    required this.timer1round,
    required this.timer2round,
    required this.timer3round,
    required this.skipConfig,
  });
}

enum MatchStatus { scheduled, playing, finished }

class Match {
  final String id;
  String team1Id;
  String team2Id;
  int team1Score;
  int team2Score;
  final DateTime dateTime;
  final String stadium;
  final String phase;
  MatchStatus status;

  Match({
    required this.id,
    required this.team1Id,
    required this.team2Id,
    this.team1Score = 0,
    this.team2Score = 0,
    required this.dateTime,
    required this.stadium,
    required this.phase,
    this.status = MatchStatus.scheduled,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'],
      team1Id: json['team1Id'],
      team2Id: json['team2Id'],
      team1Score: json['team1Score'] ?? 0,
      team2Score: json['team2Score'] ?? 0,
      dateTime: DateTime.parse(json['dateTime']),
      stadium: json['stadium'],
      phase: json['phase'],
      status: MatchStatus.values.firstWhere(
          (e) => e.toString().split('.').last == json['status'],
          orElse: () => MatchStatus.scheduled),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'team1Id': team1Id,
      'team2Id': team2Id,
      'team1Score': team1Score,
      'team2Score': team2Score,
      'dateTime': dateTime.toIso8601String(),
      'stadium': stadium,
      'phase': phase,
      'status': status.toString().split('.').last,
    };
  }
}

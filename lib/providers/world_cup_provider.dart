import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/team.dart';
import '../models/match.dart';

class GroupStanding {
  final Team team;
  int points = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  int goalsFor = 0;
  int goalsAgainst = 0;

  GroupStanding(this.team);

  int get goalDifference => goalsFor - goalsAgainst;
  int get played => wins + draws + losses;
}

class WorldCupProvider with ChangeNotifier {
  List<Team> _teams = [];
  List<Match> _matches = [];
  bool _isLoading = false;

  List<Team> get teams => _teams;
  List<Match> get matches => _matches;
  bool get isLoading => _isLoading;

  Team? get favoriteTeam {
    try {
      return _teams.firstWhere((team) => team.isFavorite);
    } catch (e) {
      return null;
    }
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String teamsJson = await rootBundle.loadString('assets/data/teams.json');
      final List<dynamic> teamsData = json.decode(teamsJson);
      _teams = teamsData.map((data) => Team.fromJson(data)).toList();

      final String matchesJson = await rootBundle.loadString('assets/data/matches.json');
      final List<dynamic> matchesData = json.decode(matchesJson);
      _matches = matchesData.map((data) => Match.fromJson(data)).toList();
      
      _updateKnockoutBrackets();
    } catch (e) {
      debugPrint('Erro ao carregar dados: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void finishMatch(String matchId) {
    final index = _matches.indexWhere((m) => m.id == matchId);
    if (index != -1) {
      _matches[index].status = MatchStatus.finished;
      _updateKnockoutBrackets();
      notifyListeners();
    }
  }

  void updateMatchScore(String matchId, int team1Score, int team2Score) {
    final index = _matches.indexWhere((m) => m.id == matchId);
    if (index != -1) {
      _matches[index].team1Score = team1Score;
      _matches[index].team2Score = team2Score;
      _matches[index].status = MatchStatus.finished;
      
      _updateKnockoutBrackets();
      notifyListeners();
    }
  }

  void _updateKnockoutBrackets() {
    final List<String> groupNames = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L'];
    Map<String, List<Team>> qualifiers = {};

    for (var g in groupNames) {
      final standings = getGroupStandings(g);
      if (standings.isNotEmpty) {
        qualifiers[g] = standings.map((s) => s.team).toList();
      }
    }

    if (qualifiers.containsKey('C') && qualifiers['C']!.isNotEmpty) {
      _updateMatchTeams('ko1', qualifiers['C']![0].id, qualifiers['A']?[1].id);
    }
    
    _advanceWinner('ko1', 'ko2', isTeam1: true); 
    _advanceWinner('ko2', 'qf1', isTeam1: true);
    _advanceWinner('qf1', 'sf1', isTeam1: true);
    _advanceWinner('sf1', 'final', isTeam1: true);
  }

  void _advanceWinner(String fromId, String toId, {required bool isTeam1}) {
    final fromIndex = _matches.indexWhere((m) => m.id == fromId);
    final toIndex = _matches.indexWhere((m) => m.id == toId);

    if (fromIndex != -1 && toIndex != -1) {
      final match = _matches[fromIndex];
      if (match.status == MatchStatus.finished) {
        String winnerId = match.team1Score >= match.team2Score ? match.team1Id : match.team2Id;
        if (winnerId != 'TBD') {
          if (isTeam1) {
            _matches[toIndex].team1Id = winnerId;
          } else {
            _matches[toIndex].team2Id = winnerId;
          }
        }
      }
    }
  }

  void _updateMatchTeams(String matchId, String? t1Id, String? t2Id) {
    final index = _matches.indexWhere((m) => m.id == matchId);
    if (index != -1) {
      if (t1Id != null && t1Id != 'TBD') _matches[index].team1Id = t1Id;
      if (t2Id != null && t2Id != 'TBD') _matches[index].team2Id = t2Id;
    }
  }

  void setFavoriteTeam(String teamId) {
    for (var team in _teams) {
      team.isFavorite = (team.id == teamId);
    }
    notifyListeners();
  }

  List<GroupStanding> getGroupStandings(String groupName) {
    final groupTeams = _teams.where((t) => t.group == groupName).toList();
    if (groupTeams.isEmpty) return [];

    final standings = groupTeams.map((t) => GroupStanding(t)).toList();
    final groupMatches = _matches.where((m) => m.phase == 'Group $groupName').toList();

    for (var match in groupMatches) {
      if (match.status == MatchStatus.finished) {
        final s1 = standings.firstWhere((s) => s.team.id == match.team1Id, orElse: () => GroupStanding(Team(id: '', name: '', flagUrl: '', group: '')));
        final s2 = standings.firstWhere((s) => s.team.id == match.team2Id, orElse: () => GroupStanding(Team(id: '', name: '', flagUrl: '', group: '')));
        
        if (s1.team.id.isNotEmpty && s2.team.id.isNotEmpty) {
          s1.goalsFor += match.team1Score; s1.goalsAgainst += match.team2Score;
          s2.goalsFor += match.team2Score; s2.goalsAgainst += match.team1Score;
          if (match.team1Score > match.team2Score) { s1.points += 3; s1.wins += 1; s2.losses += 1; }
          else if (match.team2Score > match.team1Score) { s2.points += 3; s2.wins += 1; s1.losses += 1; }
          else { s1.points += 1; s2.points += 1; s1.draws += 1; s2.draws += 1; }
        }
      }
    }
    standings.sort((a, b) {
      if (b.points != a.points) return b.points.compareTo(a.points);
      if (b.goalDifference != a.goalDifference) return b.goalDifference.compareTo(a.goalDifference);
      return b.goalsFor.compareTo(a.goalsFor);
    });
    return standings;
  }

  List<Match> get knockoutMatches => _matches.where((m) => !m.phase.startsWith('Group')).toList();
}

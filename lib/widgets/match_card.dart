import 'package:flutter/material.dart';
import '../models/match.dart' as model;
import '../models/team.dart';
import '../providers/world_cup_provider.dart';
import 'package:provider/provider.dart';

class MatchCard extends StatelessWidget {
  final model.Match match;

  const MatchCard({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WorldCupProvider>(context, listen: false);
    final team1 = provider.teams.firstWhere((t) => t.id == match.team1Id, orElse: () => Team(id: 'tbd', name: 'TBD', flagUrl: 'https://flagcdn.com/w320/un.png', group: ''));
    final team2 = provider.teams.firstWhere((t) => t.id == match.team2Id, orElse: () => Team(id: 'tbd', name: 'TBD', flagUrl: 'https://flagcdn.com/w320/un.png', group: ''));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on_outlined, size: 10, color: Colors.grey),
              const SizedBox(width: 4),
              Text(match.stadium.toUpperCase(), style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildTeam(team1, isRight: false)),
              _buildScoreSection(context, provider),
              Expanded(child: _buildTeam(team2, isRight: true)),
            ],
          ),
          const SizedBox(height: 12),
          _buildStatusAction(context, provider),
        ],
      ),
    );
  }

  Widget _buildTeam(Team team, {required bool isRight}) {
    return Column(
      crossAxisAlignment: isRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.network(
            team.flagUrl,
            width: 40,
            height: 26,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.flag, size: 26, color: Colors.grey),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          team.name.toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF1A1A1A)),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildScoreSection(BuildContext context, WorldCupProvider provider) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildScoreButton(provider, isTeam1: true),
        Container(
          width: 40,
          alignment: Alignment.center,
          child: const Text('VS', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 12)),
        ),
        _buildScoreButton(provider, isTeam1: false),
      ],
    );
  }

  Widget _buildScoreButton(WorldCupProvider provider, {required bool isTeam1}) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            if (isTeam1) {
              provider.updateMatchScore(match.id, match.team1Score + 1, match.team2Score);
            } else {
              provider.updateMatchScore(match.id, match.team1Score, match.team2Score + 1);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0E6ED)),
            ),
            child: Text(
              isTeam1 ? '${match.team1Score}' : '${match.team2Score}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF003366)),
            ),
          ),
        ),
        const SizedBox(height: 4),
        if (isTeam1 ? match.team1Score > 0 : match.team2Score > 0)
          GestureDetector(
            onTap: () {
              if (isTeam1) {
                provider.updateMatchScore(match.id, match.team1Score - 1, match.team2Score);
              } else {
                provider.updateMatchScore(match.id, match.team1Score, match.team2Score - 1);
              }
            },
            child: const Icon(Icons.remove_circle_outline, size: 14, color: Colors.redAccent),
          ),
      ],
    );
  }

  Widget _buildStatusAction(BuildContext context, WorldCupProvider provider) {
    bool isFinished = match.status == model.MatchStatus.finished;

    return InkWell(
      onTap: () => provider.finishMatch(match.id),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isFinished ? const Color(0xFFEEFFF6) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isFinished ? const Color(0xFF00C853) : const Color(0xFFE0E6ED)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFinished ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 14,
              color: isFinished ? const Color(0xFF00C853) : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              isFinished ? 'RESULTADO FINALIZADO' : 'MARCAR COMO FINALIZADO',
              style: TextStyle(
                color: isFinished ? const Color(0xFF00C853) : Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

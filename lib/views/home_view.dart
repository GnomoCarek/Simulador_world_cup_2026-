import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/world_cup_provider.dart';
import '../widgets/match_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;
  late PageController _groupPageController;

  @override
  void initState() {
    super.initState();
    _groupPageController = PageController(viewportFraction: 0.9);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WorldCupProvider>().loadData();
      }
    });
  }

  @override
  void dispose() {
    _groupPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('COPA 2026'),
      ),
      body: Consumer<WorldCupProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return IndexedStack(
            index: _selectedIndex,
            children: [
              _buildHomeTab(provider, isLandscape),
              _buildGroupsTab(provider, isLandscape),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: Colors.white,
          currentIndex: _selectedIndex,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          onTap: (index) => setState(() => _selectedIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.sports_soccer),
              label: 'Simulador',
              activeIcon: Icon(Icons.sports_soccer, size: 28),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.leaderboard),
              label: 'Classificação',
              activeIcon: Icon(Icons.leaderboard, size: 28),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(WorldCupProvider provider, bool isLandscape) {
    final List<String> groups = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L'];
    
    if (isLandscape) {
      return Row(
        children: [
          Expanded(flex: 1, child: SingleChildScrollView(child: _buildFavoriteTeamHeader(provider, isLandscape))),
          const VerticalDivider(width: 1),
          Expanded(flex: 2, child: _buildGroupCarousel(provider, groups)),
        ],
      );
    }

    return Column(
      children: [
        _buildFavoriteTeamHeader(provider, isLandscape),
        const SizedBox(height: 10),
        Expanded(child: _buildGroupCarousel(provider, groups)),
      ],
    );
  }

  Widget _buildGroupCarousel(WorldCupProvider provider, List<String> groups) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('GRUPOS', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
              Icon(Icons.swipe_left_outlined, size: 20, color: Colors.blueGrey.withValues(alpha: 0.5)),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _groupPageController,
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final groupName = groups[index];
              final matches = provider.matches.where((m) => m.phase == 'Group $groupName').toList();
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  elevation: 6,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blue.shade900, Colors.blue.shade700],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Text(
                            'GRUPO $groupName',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            color: Colors.white,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(8),
                              itemCount: matches.length,
                              separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
                              itemBuilder: (context, mIndex) => MatchCard(match: matches[mIndex]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGroupsTab(WorldCupProvider provider, bool isLandscape) {
    final List<String> groupNames = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L'];
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isLandscape ? 3 : 1,
        childAspectRatio: isLandscape ? 0.75 : 1.15,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: groupNames.length,
      itemBuilder: (context, index) {
        final groupName = groupNames[index];
        final standings = provider.getGroupStandings(groupName);
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Text(
                    'GRUPO $groupName',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ),
                _buildTableHeader(),
                Expanded(
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: standings.length,
                    itemBuilder: (context, sIndex) => _buildTableRow(standings[sIndex], sIndex + 1),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      color: const Color(0xFFF1F4F8),
      child: const Row(
        children: [
          Expanded(flex: 1, child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 10))),
          Expanded(flex: 4, child: Text('SELEÇÃO', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 10))),
          Expanded(flex: 1, child: Text('P', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 10))),
          Expanded(flex: 1, child: Text('J', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 10))),
          Expanded(flex: 1, child: Text('S', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 10))),
        ],
      ),
    );
  }

  Widget _buildTableRow(dynamic s, int position) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
        color: position <= 2 ? const Color(0xFFEEFFF6) : null,
      ),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text('$position', style: TextStyle(fontWeight: position <= 2 ? FontWeight.bold : FontWeight.normal, color: position <= 2 ? Colors.green.shade700 : Colors.blueGrey))),
          Expanded(
            flex: 4,
            child: Row(
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(2), child: Image.network(s.team.flagUrl, width: 22, height: 14, fit: BoxFit.cover)),
                const SizedBox(width: 10),
                Flexible(child: Text(s.team.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
          Expanded(flex: 1, child: Text('${s.points}', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary))),
          Expanded(flex: 1, child: Text('${s.played}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))),
          Expanded(flex: 1, child: Text('${s.goalDifference}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))),
        ],
      ),
    );
  }

  Widget _buildFavoriteTeamHeader(WorldCupProvider provider, bool isLandscape) {
    final favorite = provider.favoriteTeam;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Theme.of(context).colorScheme.primary, const Color(0xFF0055AA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.26), blurRadius: 15, offset: const Offset(0, 4))],
        borderRadius: isLandscape ? null : const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Text('MEU TIME DO CORAÇÃO', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            if (favorite != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(favorite.flagUrl, width: 48, height: 32, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      favorite.name.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
            ] else
              const Text('NENHUM SELECIONADO', style: TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _showChangeFavoriteDialog(context, provider),
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('TROCAR TIME'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Colors.black87,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangeFavoriteDialog(BuildContext context, WorldCupProvider provider) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('ESCOLHA SUA SELEÇÃO', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.of(context).size.height * 0.7,
            child: ListView.separated(
              itemCount: provider.teams.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF0F0F0)),
              itemBuilder: (context, index) {
                final team = provider.teams[index];
                return ListTile(
                  leading: ClipRRect(borderRadius: BorderRadius.circular(2), child: Image.network(team.flagUrl, width: 32, height: 20, fit: BoxFit.cover)),
                  title: Text(team.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Grupo ${team.group}', style: const TextStyle(fontSize: 12)),
                  onTap: () {
                    provider.setFavoriteTeam(team.id);
                    Navigator.pop(dialogContext);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}

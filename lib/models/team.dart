class Team {
  final String id;
  final String name;
  final String flagUrl;
  final String group;
  bool isFavorite;

  Team({
    required this.id,
    required this.name,
    required this.flagUrl,
    required this.group,
    this.isFavorite = false,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'],
      flagUrl: json['flagUrl'],
      group: json['group'],
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'flagUrl': flagUrl,
      'group': group,
      'isFavorite': isFavorite,
    };
  }
}

class Watchlist {
  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });

  final String id;
  final String name;
  final List<String> symbols;

  Watchlist copyWith({String? name, List<String>? symbols}) {
    return Watchlist(
      id: id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
    );
  }

  Map<String, Object> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  factory Watchlist.fromJson(Map<String, Object?> json) {
    final raw = json['symbols'];
    final symbols = raw is List
        ? raw.whereType<String>().toList(growable: false)
        : const <String>[];
    return Watchlist(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      symbols: symbols,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Watchlist &&
        other.id == id &&
        other.name == name &&
        _sameStrings(other.symbols, symbols);
  }

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(symbols));
}

bool _sameStrings(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

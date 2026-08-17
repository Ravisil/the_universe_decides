import 'dart:convert';

import 'package:flutter/services.dart';

/// One of the 36 lâminas of the Baralho Cigano.
///
/// Every field comes from the deck manual bundled as `assets/deck/`; nothing
/// here is generated at runtime.
class CiganoCard {
  const CiganoCard({
    required this.number,
    required this.name,
    required this.alternateNames,
    required this.playingCard,
    required this.orixa,
    required this.element,
    required this.polarity,
    required this.keywords,
    required this.summary,
    required this.symbolism,
    required this.message,
    required this.petitLenormand,
    required this.description,
  });

  /// 1..36. Also the card's numeric value in the Síntese calculation.
  final int number;

  final String name;
  final List<String> alternateNames;

  /// Correspondence in the ordinary 52-card deck, e.g. "Nove de Copas".
  final String playingCard;

  /// Associated Orixá or spiritual line, empty when the manual gives none.
  final String orixa;

  /// "Terra", "Água", "Ar", "Fogo", or a combination.
  final String element;

  /// "Positiva" or "Negativa".
  final String polarity;

  final String keywords;
  final String summary;
  final String symbolism;
  final String message;

  /// Equivalent lâmina in the Petit Lenormand naming.
  final String petitLenormand;

  final String description;

  bool get isPositive => polarity.toLowerCase().startsWith('pos');

  /// Two artwork variants ship for every card: a modern illustrated deck and
  /// the traditional one that prints the playing-card inset.
  String get modernAsset =>
      'assets/cards/modern/${number.toString().padLeft(2, '0')}.jpg';
  String get classicAsset =>
      'assets/cards/classic/${number.toString().padLeft(2, '0')}.jpg';

  static CiganoCard fromJson(Map<String, dynamic> json) => CiganoCard(
    number: json['number'] as int,
    name: json['name'] as String? ?? '',
    alternateNames:
        (json['alternateNames'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(growable: false),
    playingCard: json['playingCard'] as String? ?? '',
    orixa: json['orixa'] as String? ?? '',
    element: json['element'] as String? ?? '',
    polarity: json['polarity'] as String? ?? '',
    keywords: json['keywords'] as String? ?? '',
    summary: json['summary'] as String? ?? '',
    symbolism: json['symbolism'] as String? ?? '',
    message: json['message'] as String? ?? '',
    petitLenormand: json['petitLenormand'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );
}

/// The loaded deck, indexed by card number.
class CiganoDeck {
  const CiganoDeck(this._byNumber);

  final Map<int, CiganoCard> _byNumber;

  int get length => _byNumber.length;

  /// The card numbered [number] (1..36).
  CiganoCard card(int number) {
    final card = _byNumber[number];
    if (card == null) {
      throw ArgumentError.value(number, 'number', 'no such card in the deck');
    }
    return card;
  }

  List<CiganoCard> get all {
    final numbers = _byNumber.keys.toList()..sort();
    return numbers.map((n) => _byNumber[n]!).toList(growable: false);
  }

  static CiganoDeck parse(String jsonSource) {
    final decoded = jsonDecode(jsonSource);
    if (decoded is! List) {
      throw const FormatException('deck asset must be a JSON list');
    }
    final byNumber = <int, CiganoCard>{};
    for (final entry in decoded) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('deck entries must be JSON objects');
      }
      final card = CiganoCard.fromJson(entry);
      byNumber[card.number] = card;
    }
    return CiganoDeck(byNumber);
  }

  static Future<CiganoDeck> load([AssetBundle? bundle]) async {
    final source = await (bundle ?? rootBundle)
        .loadString('assets/deck/cigano_deck.json');
    return parse(source);
  }
}

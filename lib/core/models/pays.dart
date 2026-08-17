import '../utils/formatters.dart';

/// Destination d'approvisionnement proposée aux groupages et aux sondages.
class Pays {
  final int id;
  final String nom;
  final String codeIso;
  final String? emojiDrapeau;
  final bool actif;

  const Pays({
    required this.id,
    required this.nom,
    required this.codeIso,
    this.emojiDrapeau,
    required this.actif,
  });

  factory Pays.fromJson(Map<String, dynamic> json) => Pays(
        id: Json.entier(json['id']),
        nom: json['nom'] as String? ?? '',
        codeIso: json['codeIso'] as String? ?? '',
        emojiDrapeau: json['emojiDrapeau'] as String?,
        actif: Json.booleen(json['actif'], defaut: true),
      );

  /// Libellé affiché sur les badges, ex. `Chine 🇨🇳`.
  String get libelle => emojiDrapeau == null || emojiDrapeau!.isEmpty ? nom : '$nom $emojiDrapeau';
}

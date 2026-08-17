import '../utils/formatters.dart';

/// Notification affichée dans le centre de notifications.
///
/// Le backend transmet les deux langues ; l'application choisit la variante
/// correspondant à la locale active.
class NotificationItem {
  final int id;
  final String type;
  final String titreFr;
  final String? titreEn;
  final String corpsFr;
  final String? corpsEn;
  final bool lue;
  final String? lienAction;
  final DateTime? creeLe;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.titreFr,
    this.titreEn,
    required this.corpsFr,
    this.corpsEn,
    required this.lue,
    this.lienAction,
    this.creeLe,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: Json.entier(json['id']),
        type: json['type'] as String? ?? 'SYSTEME',
        titreFr: json['titreFr'] as String? ?? '',
        titreEn: json['titreEn'] as String?,
        corpsFr: json['corpsFr'] as String? ?? '',
        corpsEn: json['corpsEn'] as String?,
        lue: Json.booleen(json['lue']),
        lienAction: json['lienAction'] as String?,
        creeLe: Json.dateHeure(json['createdAt']),
      );

  NotificationItem copyWith({bool? lue}) => NotificationItem(
        id: id,
        type: type,
        titreFr: titreFr,
        titreEn: titreEn,
        corpsFr: corpsFr,
        corpsEn: corpsEn,
        lue: lue ?? this.lue,
        lienAction: lienAction,
        creeLe: creeLe,
      );

  String titre({required bool enFrancais}) {
    if (enFrancais) return titreFr;
    return (titreEn == null || titreEn!.isEmpty) ? titreFr : titreEn!;
  }

  String corps({required bool enFrancais}) {
    if (enFrancais) return corpsFr;
    return (corpsEn == null || corpsEn!.isEmpty) ? corpsFr : corpsEn!;
  }

  String anciennete({required bool enFrancais}) =>
      Formatters.depuis(creeLe, enFrancais: enFrancais);

  bool get estPaiement => type == 'PAIEMENT';
}

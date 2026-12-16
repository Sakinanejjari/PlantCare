/// Fiche d'information d'une maladie (ou d'une feuille saine).
class FicheMaladie {
  final String id;
  final String classeModele;
  final String nomMaladie;
  final String plante;
  final bool saine;
  final String description;
  final List<String> symptomes;
  final List<String> causes;
  final List<String> traitement;
  final String arrosage;
  final String entretien;
  final String surveillance;
  final String hygiene;
  final String prevention;
  final String source;
  final String? imageIllustrative;

  const FicheMaladie({
    required this.id,
    required this.classeModele,
    required this.nomMaladie,
    required this.plante,
    required this.saine,
    required this.description,
    required this.symptomes,
    required this.causes,
    required this.traitement,
    required this.arrosage,
    required this.entretien,
    required this.surveillance,
    required this.hygiene,
    required this.prevention,
    required this.source,
    this.imageIllustrative,
  });

  factory FicheMaladie.fromJson(Map<String, dynamic> json) {
    List<String> liste(String cle) => (json[cle] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();

    String texte(String cle) => json[cle] as String? ?? '';

    return FicheMaladie(
      id: json['id'] as String,
      classeModele: json['classe_modele'] as String,
      nomMaladie: json['nom_maladie'] as String,
      plante: texte('plante'),
      saine: json['saine'] as bool? ?? false,
      description: texte('description'),
      symptomes: liste('symptomes'),
      causes: liste('causes'),
      traitement: liste('traitement'),
      arrosage: texte('arrosage'),
      entretien: texte('entretien'),
      surveillance: texte('surveillance'),
      hygiene: texte('hygiene'),
      prevention: texte('prevention'),
      source: texte('source'),
      imageIllustrative: json['image_illustrative'] as String?,
    );
  }
}

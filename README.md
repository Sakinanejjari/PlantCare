# PlantCare AI

Application mobile intelligente de détection des maladies des plantes (Flutter + TensorFlow Lite).

## Tester le projet rapidement (sans rien installer)

Le modèle IA (**`assets/modele/plantcare_model.tflite`**, MobileNetV2, 38 classes PlantVillage) et les **38 fiches maladies en français** (**`assets/connaissances/maladies.json`**) sont **directement embarqués** dans le projet.

### Sur Android (téléphone ou émulateur — 100 % hors ligne)
```bash
flutter pub get
flutter run
```
Aucune installation Python, aucun serveur externe et aucune connexion Internet ne sont nécessaires.

### Images de test fournies
Le dossier **`ml/images_test/`** contient 4 photos de feuilles prêtes à tester :
- `tomate_saine.jpg`
- `tomate_mildiou.jpg`
- `tomate_alternariose.jpg`
- `pomme_de_terre_alternariose.jpg`

### Parcours de test
1. **Connexion / Inscription** (authentification locale SQLite + BCrypt).
2. **Prendre une photo** (caméra) ou **Importer une image** (galerie).
3. **Analyser** → affichage du diagnostic, du score de confiance, du Top 3 et de la fiche conseils associée.
4. **Conseils** → consultation des 38 fiches par plante ou par recherche.
5. **Profil** → consultation des informations du compte et déconnexion.

---

## Captures d'écran

### Authentification & Profil
| Connexion | Inscription | Profil |
| :---: | :---: | :---: |
| ![Connexion](docs/screenshots/connexion.png) | ![Inscription](docs/screenshots/inscription.png) | ![Profil](docs/screenshots/profil.jpg) |

### Accueil, Caméra & Aperçu
| Accueil | Caméra | Aperçu avant analyse |
| :---: | :---: | :---: |
| ![Accueil](docs/screenshots/accueil.jpg) | ![Caméra](docs/screenshots/camera.jpg) | ![Aperçu](docs/screenshots/apercu.jpg) |

### Diagnostic IA & Conseils
| Diagnostic IA | Fiche conseils associée | Page Conseils (38 fiches) |
| :---: | :---: | :---: |
| ![Diagnostic IA](docs/screenshots/diagnostic.jpg) | ![Fiche conseils](docs/screenshots/diagnostic_fiche.png) | ![Conseils](docs/screenshots/conseils.jpg) |

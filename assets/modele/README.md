# Modèle TensorFlow Lite — PlantCare AI

Ce dossier contient le modèle embarqué **hors ligne** pour Android / iOS (`tflite_flutter`) :

- `plantcare_model.tflite` (**4,35 Mo**, MobileNetV2, 38 classes PlantVillage, opérations TFLite natives XNNPACK)
- `labels.txt` (**38 lignes**, ordre exact des sorties du modèle — inclut les 6 identifiants exacts de `assets/connaissances/maladies.json` : `Potato___Early_blight`, `Potato___Late_blight`, `Potato___healthy`, `Tomato___Early_blight`, `Tomato___Late_blight`, `Tomato___healthy`)

## Origine & licence

- **Architecture :** MobileNetV2 (PlantVillage, 38 classes)
- **Accuracy de validation annoncée :** 94,17 % (`val_accuracy: 0.9417`)
- **Source :** `SamiHotak/Plant-Disease-Detection-System-using-TFLite-Flutter-` (licence MIT)

## Paramètres attendus par `lib/modele_ia.dart`

- **Entrée :** tenseur `float32` de forme `[1, 224, 224, 3]` (RGB)
- **Normalisation :** `NormalisationImage.brut255` (`0.0` à `255.0`) — le prétraitement MobileNetV2 est **intégré dans le graphe TFLite** (ne surtout pas diviser par 255 ni normaliser en `[-1, 1]`).
- **Sortie :** vecteur `float32 [1, 38]` de probabilités (somme = `1.0`) dans l'ordre de `labels.txt`.
- **Seuil de confiance par défaut :** `0.70` (70 %).

## Vérification effectuée en local (`ai-edge-litert`)

- `pomme_de_terre_alternariose.jpg` → `Potato___Early_blight` (**99,7 %**)
- `tomate_mildiou.jpg` → `Tomato___Late_blight` (**97,5 %**)
- `tomate_saine.jpg` → `Tomato___healthy` (**100,0 %**)
- 2 images supplémentaires `Tomato___Early_blight` → **90,6 %** et **98,1 %**

> **Remarque :** pour entraîner un modèle personnalisé à 6 classes (spécialisé Tomate & Pomme de terre pour le rapport), utilisez `ml/train_plantcare_model.ipynb` sur Google Colab (pensez alors à remettre `NormalisationImage.moinsUnAUn` dans `lib/modele_ia.dart` si la normalisation n'est pas dans le graphe).

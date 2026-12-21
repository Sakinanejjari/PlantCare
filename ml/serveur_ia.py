"""Serveur d'inférence IA local (FastAPI + ONNX Runtime) pour PlantCare AI.

Exécute le vrai modèle MobileNetV2 (PlantVillage, 38 classes) exporté en ONNX
(`onnx-community/mobilenet_v2_1.0_224-plant-disease-identification-ONNX`)
afin de permettre les tests réels depuis Flutter Web (Chrome).

Sur Android, l'application continue d'utiliser `tflite_flutter` nativement.
"""

from __future__ import annotations

import io
import json
import math
from pathlib import Path

import numpy as np
import onnxruntime as ort
from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image, ImageOps

BASE_DIR = Path(__file__).resolve().parent
MODEL_DIR = BASE_DIR / "modele_onnx"
MODEL_PATH = MODEL_DIR / "model.onnx"
CONFIG_PATH = MODEL_DIR / "config.json"

# Correspondance exacte vers les `classe_modele` de assets/connaissances/maladies.json
CORRESPONDANCE_MALADIES_JSON: dict[str, str] = {
    "Apple Scab": "Apple___Apple_scab",
    "Apple with Black Rot": "Apple___Black_rot",
    "Cedar Apple Rust": "Apple___Cedar_apple_rust",
    "Healthy Apple": "Apple___healthy",
    "Healthy Blueberry Plant": "Blueberry___healthy",
    "Cherry with Powdery Mildew": "Cherry___Powdery_mildew",
    "Healthy Cherry Plant": "Cherry___healthy",
    "Corn (Maize) with Cercospora and Gray Leaf Spot": "Corn___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn (Maize) with Common Rust": "Corn___Common_rust",
    "Corn (Maize) with Northern Leaf Blight": "Corn___Northern_Leaf_Blight",
    "Healthy Corn (Maize) Plant": "Corn___healthy",
    "Grape with Black Rot": "Grape___Black_rot",
    "Grape with Esca (Black Measles)": "Grape___Esca_(Black_Measles)",
    "Grape with Isariopsis Leaf Spot": "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)",
    "Healthy Grape Plant": "Grape___healthy",
    "Orange with Citrus Greening": "Orange___Haunglongbing_(Citrus_greening)",
    "Peach with Bacterial Spot": "Peach___Bacterial_spot",
    "Healthy Peach Plant": "Peach___healthy",
    "Bell Pepper with Bacterial Spot": "Pepper,_bell___Bacterial_spot",
    "Healthy Bell Pepper Plant": "Pepper,_bell___healthy",
    "Potato with Early Blight": "Potato___Early_blight",
    "Potato with Late Blight": "Potato___Late_blight",
    "Healthy Potato Plant": "Potato___healthy",
    "Healthy Raspberry Plant": "Raspberry___healthy",
    "Healthy Soybean Plant": "Soybean___healthy",
    "Squash with Powdery Mildew": "Squash___Powdery_mildew",
    "Strawberry with Leaf Scorch": "Strawberry___Leaf_scorch",
    "Healthy Strawberry Plant": "Strawberry___healthy",
    "Tomato with Bacterial Spot": "Tomato___Bacterial_spot",
    "Tomato with Early Blight": "Tomato___Early_blight",
    "Tomato with Late Blight": "Tomato___Late_blight",
    "Tomato with Leaf Mold": "Tomato___Leaf_Mold",
    "Tomato with Septoria Leaf Spot": "Tomato___Septoria_leaf_spot",
    "Tomato with Spider Mites or Two-spotted Spider Mite": "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato with Target Spot": "Tomato___Target_Spot",
    "Tomato Yellow Leaf Curl Virus": "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato Mosaic Virus": "Tomato___Tomato_mosaic_virus",
    "Healthy Tomato Plant": "Tomato___healthy",
}

app = FastAPI(title="PlantCare AI — Serveur local ONNX")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


def _charger_modele() -> tuple[ort.InferenceSession, str, dict[int, str]]:
    if not MODEL_PATH.exists() or not CONFIG_PATH.exists():
        raise FileNotFoundError(
            f"Fichiers manquants dans {MODEL_DIR} (model.onnx / config.json)."
        )
    config = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    id2label = {int(k): v for k, v in config["id2label"].items()}
    session = ort.InferenceSession(
        str(MODEL_PATH), providers=["CPUExecutionProvider"]
    )
    input_name = session.get_inputs()[0].name
    return session, input_name, id2label


SESSION, INPUT_NAME, ID2LABEL = _charger_modele()


def _pretraiter_image(image_bytes: bytes) -> np.ndarray:
    """Reproduit exactement preprocessor_config.json du modèle :
    - resize shortest edge -> 256 (bilinear)
    - center crop -> 224x224
    - rescale / 255.0
    - normalize (x - 0.5) / 0.5 -> [-1, 1]
    - format NCHW [1, 3, 224, 224] float32
    """
    with Image.open(io.BytesIO(image_bytes)) as img:
        img = ImageOps.exif_transpose(img).convert("RGB")
        w, h = img.size
        if w < h:
            new_w = 256
            new_h = int(round(h * 256 / w))
        else:
            new_h = 256
            new_w = int(round(w * 256 / h))
        img = img.resize((new_w, new_h), Image.Resampling.BILINEAR)

        left = (new_w - 224) // 2
        top = (new_h - 224) // 2
        img = img.crop((left, top, left + 224, top + 224))

        arr = np.asarray(img, dtype=np.float32) / 255.0
        arr = (arr - 0.5) / 0.5
        arr = np.transpose(arr, (2, 0, 1))  # HWC -> CHW
        return np.expand_dims(arr, axis=0)  # [1, 3, 224, 224]


def _softmax(logits: np.ndarray) -> np.ndarray:
    shifted = logits - np.max(logits)
    exps = np.exp(shifted)
    return exps / np.sum(exps)


@app.get("/health")
def health() -> dict[str, object]:
    return {
        "status": "ok",
        "modele": "mobilenet_v2_1.0_224-plant-disease-identification-ONNX",
        "nombre_classes": len(ID2LABEL),
        "classes_couvertes_json": list(CORRESPONDANCE_MALADIES_JSON.values()),
    }


@app.post("/predict")
async def predict(request: Request) -> dict[str, object]:
    body = await request.body()
    if not body:
        raise HTTPException(status_code=400, detail="Image vide.")

    try:
        tenseur = _pretraiter_image(body)
    except Exception as exc:
        raise HTTPException(
            status_code=400,
            detail=f"Image illisible ou format non accepté : {exc}",
        ) from exc

    try:
        sorties = SESSION.run(None, {INPUT_NAME: tenseur})[0][0]
        probs = _softmax(sorties.astype(np.float64))
    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Erreur pendant l'inférence ONNX : {exc}",
        ) from exc

    indices_tries = np.argsort(probs)[::-1]
    meilleur_idx = int(indices_tries[0])
    label_brut = ID2LABEL[meilleur_idx]
    classe_predite = CORRESPONDANCE_MALADIES_JSON.get(label_brut, label_brut)
    score_confiance = float(probs[meilleur_idx])

    top_scores: dict[str, float] = {}
    for idx in indices_tries[:5]:
        brut = ID2LABEL[int(idx)]
        cle = CORRESPONDANCE_MALADIES_JSON.get(brut, brut)
        val = float(probs[int(idx)])
        if math.isfinite(val):
            top_scores[cle] = round(val, 6)

    return {
        "classe_predite": classe_predite,
        "label_modele": label_brut,
        "score_confiance": round(score_confiance, 6),
        "scores_par_classe": top_scores,
        "modele": "mobilenet_v2_1.0_224-plant-disease-identification-ONNX",
    }

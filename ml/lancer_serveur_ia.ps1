# Lance le serveur IA local (FastAPI + ONNX MobileNetV2 PlantVillage)
Set-Location (Split-Path -Parent $PSScriptRoot)
& "$PSScriptRoot\.venv\Scripts\uvicorn.exe" ml.serveur_ia:app --host 127.0.0.1 --port 8000

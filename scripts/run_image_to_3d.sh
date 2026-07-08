#!/usr/bin/env bash
set -e

if [ "$#" -lt 2 ]; then
  echo "Uso: bash scripts/run_image_to_3d.sh <imagem.jpg/png> <save_path>"
  echo "Exemplo: bash scripts/run_image_to_3d.sh busto.jpg busto_final"
  exit 1
fi

IMAGE_NAME="$1"
SAVE_PATH="$2"

BASENAME="${IMAGE_NAME%.*}"

echo "======================================"
echo "Processando imagem: data/${IMAGE_NAME}"
echo "Save path: ${SAVE_PATH}"
echo "======================================"

python process.py "data/${IMAGE_NAME}"

python main.py \
  --config configs/image.yaml \
  input="data/${BASENAME}_rgba.png" \
  save_path="${SAVE_PATH}"

python main2.py \
  --config configs/image.yaml \
  input="data/${BASENAME}_rgba.png" \
  save_path="${SAVE_PATH}" \
  mesh_format=glb

kire "logs/${SAVE_PATH}.glb" \
  --save_video "logs/${SAVE_PATH}_360.mp4" \
  --wogui

echo "Finalizado."
echo "Modelo 3D: logs/${SAVE_PATH}.glb"
echo "Vídeo 360: logs/${SAVE_PATH}_360.mp4"

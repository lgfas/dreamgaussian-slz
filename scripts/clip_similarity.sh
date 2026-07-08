#!/usr/bin/env bash
set -e

echo "Busto"
python -m kiui.cli.clip_sim data/busto-em-pe_rgba.png logs/busto_final.glb

echo "Leão"
python -m kiui.cli.clip_sim data/leao-em-pe_rgba.png logs/leao.glb

echo "Poste"
python -m kiui.cli.clip_sim data/poste_rgba.png logs/poste.glb

echo "Canhão"
python -m kiui.cli.clip_sim data/canhao_rgba.png logs/canhao.glb

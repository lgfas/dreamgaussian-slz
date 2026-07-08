# DreamGaussian - Experimentos Image-to-3D com imagens de São Luís

Este repositório contém o ambiente Docker, scripts e instruções usados para executar experimentos com o modelo DreamGaussian em imagens reais de pontos/objetos de São Luís - MA, como parte de um artigo acadêmico de Computação Gráfica.

## Objetivo

Reproduzir a etapa **Image-to-3D** do DreamGaussian com imagens próprias e comparar os resultados com dois modelos utilizados como baseline: **Zero-1-to-3/Zero123** e **One-2-3-45**.

As imagens utilizadas foram:

- Busto de Artur Azevedo;
- Leão do Palácio dos Leões;
- Poste do Centro Histórico;
- Canhão.

## Base do projeto

Este ambiente utiliza o repositório oficial do DreamGaussian:

https://github.com/dreamgaussian/dreamgaussian

O código oficial é clonado automaticamente durante o build do Docker.

## Hardware utilizado

- GPU: NVIDIA GeForce RTX 3060 12GB
- Ambiente: Docker
- Imagem base: `pytorch/pytorch:2.1.2-cuda11.8-cudnn8-devel`

## Principais adaptações

O Dockerfile aplica adaptações para permitir a execução em ambiente Docker/headless:

- instalação manual das dependências principais;
- compilação de `diff-gaussian-rasterization`;
- instalação de `simple-knn`;
- instalação de `nvdiffrast`;
- instalação de `kiuikit`;
- remoção/desativação das chamadas de GUI com `dearpygui`;
- uso do renderizador `kire` com `--wogui` para gerar vídeos 360 graus.

## Estrutura do repositório

```text
.
├── Dockerfile
├── docker-compose.yml
├── scripts/
│   ├── run_image_to_3d.sh
│   ├── run_all_slz.sh
│   └── clip_similarity.sh
├── docs/
├── data/
└── logs/

# DreamGaussian SLZ - Image-to-3D com Docker

Este repositório contém o ambiente Docker e os comandos utilizados para executar experimentos com o modelo **DreamGaussian** em imagens reais de objetos/pontos de São Luís - MA.

O projeto foi desenvolvido para um artigo acadêmico de Computação Gráfica, com foco em reconstrução **Image-to-3D** e comparação com os modelos **Zero-1-to-3/Zero123** e **One-2-3-45**.

## Repositório original

Este projeto utiliza como base o repositório oficial do DreamGaussian:

https://github.com/dreamgaussian/dreamgaussian

Durante o build do Docker, o código oficial é clonado automaticamente para dentro do container.

## Hardware utilizado

- GPU: NVIDIA GeForce RTX 3060 12GB
- Ambiente: Docker
- CUDA no container: 11.8
- Imagem base: `pytorch/pytorch:2.1.2-cuda11.8-cudnn8-devel`

## Estrutura do projeto

```text
.
├── Dockerfile
├── docker-compose.yml
├── README.md
├── data/
├── logs/
├── docs/
└── scripts/
```

## Pastas principais

### `data/`

Pasta usada para colocar as imagens de entrada.

Exemplos:

```text
data/busto-em-pe.jpg
data/leao-em-pe.jpg
data/poste.jpg
data/canhao.jpg
```

Após o pré-processamento, o DreamGaussian gera imagens RGBA, por exemplo:

```text
data/busto-em-pe_rgba.png
data/leao-em-pe_rgba.png
data/poste_rgba.png
data/canhao_rgba.png
```

### `logs/`

Pasta onde ficam os resultados gerados pelo DreamGaussian.

Exemplos:

```text
logs/busto_final.glb
logs/busto_final_360.mp4
logs/leao.glb
logs/leao_360.mp4
logs/poste.glb
logs/poste_360.mp4
logs/canhao.glb
logs/canhao_360.mp4
```

### `docs/`

Pasta com documentos auxiliares, planejamento experimental e tabelas usadas no artigo.

### `scripts/`

Pasta com scripts auxiliares usados como documentação do fluxo. Como o `docker-compose.yml` deste projeto mapeia apenas `data/` e `logs/`, os comandos principais estão descritos manualmente neste README para serem executados diretamente dentro do container.

## Adaptações feitas no Docker

O `Dockerfile` aplica algumas modificações para permitir executar o DreamGaussian em ambiente Docker/headless:

- usa a imagem `pytorch/pytorch:2.1.2-cuda11.8-cudnn8-devel`;
- instala dependências do sistema operacional;
- clona o DreamGaussian oficial;
- instala dependências Python com versões compatíveis;
- compila `diff-gaussian-rasterization`;
- instala `simple-knn`;
- instala `nvdiffrast`;
- instala `kiuikit`;
- remove chamadas à interface gráfica `dearpygui`;
- força o código a rodar sem GUI;
- permite renderizar vídeos com `kire --wogui`.

## Como rodar

Todos os comandos abaixo devem ser executados na pasta raiz do projeto, no host, exceto quando indicado que o comando é dentro do container.

## 1. Construir a imagem Docker

```bash
docker compose build
```

Esse comando monta o ambiente com DreamGaussian e todas as dependências.

## 2. Subir o container

```bash
docker compose up -d
```

Esse comando inicia o container em segundo plano.

## 3. Entrar no container

```bash
docker compose exec dreamgaussian bash
```

Depois disso, o terminal estará dentro do container, normalmente em:

```bash
/workspace
```

Os comandos do DreamGaussian devem ser executados dentro do container.

## 4. Verificar se a GPU está disponível

Dentro do container:

```bash
nvidia-smi
```

Se a RTX 3060 aparecer, o container está acessando a GPU corretamente.

## Fluxo utilizado no DreamGaussian

Para cada objeto, seguimos este fluxo:

1. pré-processar a imagem;
2. executar a etapa Gaussian;
3. executar a etapa de refinamento da malha;
4. exportar o modelo 3D em `.glb`;
5. gerar vídeo 360 graus;
6. calcular CLIP-Similarity.

## Comandos principais

## 1. Pré-processamento da imagem

Exemplo:

```bash
python process.py data/busto-em-pe.jpg
```

Esse comando remove o fundo, centraliza o objeto e gera uma imagem RGBA:

```text
data/busto-em-pe_rgba.png
```

Também é possível usar maior resolução:

```bash
python process.py data/busto-em-pe.jpg --size 512
```

## 2. Etapa Gaussian

Exemplo:

```bash
python main.py \
  --config configs/image.yaml \
  input=data/busto-em-pe_rgba.png \
  save_path=busto_final
```

Esse comando executa a primeira etapa do DreamGaussian e salva resultados intermediários em `logs/`.

## 3. Refinamento da malha 3D

Exemplo:

```bash
python main2.py \
  --config configs/image.yaml \
  input=data/busto-em-pe_rgba.png \
  save_path=busto_final \
  mesh_format=glb
```

Esse comando refina a malha e exporta o modelo final em formato `.glb`.

Resultado esperado:

```text
logs/busto_final.glb
```

## 4. Gerar vídeo 360 graus

Exemplo:

```bash
kire logs/busto_final.glb \
  --save_video logs/busto_final_360.mp4 \
  --wogui
```

Esse comando gera um vídeo 360 graus do modelo 3D.

Resultado esperado:

```text
logs/busto_final_360.mp4
```

## 5. Calcular CLIP-Similarity

Exemplo:

```bash
python -m kiui.cli.clip_sim \
  data/busto-em-pe_rgba.png \
  logs/busto_final.glb
```

Essa métrica compara a imagem de entrada com o modelo 3D gerado.

## Comandos usados nos experimentos

## Busto

```bash
python process.py data/busto-em-pe.jpg

python main.py \
  --config configs/image.yaml \
  input=data/busto-em-pe_rgba.png \
  save_path=busto_final

python main2.py \
  --config configs/image.yaml \
  input=data/busto-em-pe_rgba.png \
  save_path=busto_final \
  mesh_format=glb

kire logs/busto_final.glb \
  --save_video logs/busto_final_360.mp4 \
  --wogui

python -m kiui.cli.clip_sim \
  data/busto-em-pe_rgba.png \
  logs/busto_final.glb
```

## Leão

```bash
python process.py data/leao-em-pe.jpg

python main.py \
  --config configs/image.yaml \
  input=data/leao-em-pe_rgba.png \
  save_path=leao

python main2.py \
  --config configs/image.yaml \
  input=data/leao-em-pe_rgba.png \
  save_path=leao \
  mesh_format=glb

kire logs/leao.glb \
  --save_video logs/leao_360.mp4 \
  --wogui

python -m kiui.cli.clip_sim \
  data/leao-em-pe_rgba.png \
  logs/leao.glb
```

## Poste

```bash
python process.py data/poste.jpg

python main.py \
  --config configs/image.yaml \
  input=data/poste_rgba.png \
  save_path=poste

python main2.py \
  --config configs/image.yaml \
  input=data/poste_rgba.png \
  save_path=poste \
  mesh_format=glb

kire logs/poste.glb \
  --save_video logs/poste_360.mp4 \
  --wogui

python -m kiui.cli.clip_sim \
  data/poste_rgba.png \
  logs/poste.glb
```

## Canhão

```bash
python process.py data/canhao.jpg

python main.py \
  --config configs/image.yaml \
  input=data/canhao_rgba.png \
  save_path=canhao

python main2.py \
  --config configs/image.yaml \
  input=data/canhao_rgba.png \
  save_path=canhao \
  mesh_format=glb

kire logs/canhao.glb \
  --save_video logs/canhao_360.mp4 \
  --wogui

python -m kiui.cli.clip_sim \
  data/canhao_rgba.png \
  logs/canhao.glb
```

## Text-to-3D

Também foi realizado um teste de geração por texto.

Exemplo:

```bash
python main.py \
  --config configs/text.yaml \
  prompt="a 3D bust statue, grey stone material, realistic, highly detailed" \
  save_path=busto_texto

python main2.py \
  --config configs/text.yaml \
  prompt="a 3D bust statue, grey stone material, realistic, highly detailed" \
  save_path=busto_texto \
  mesh_format=glb

kire logs/busto_texto.glb \
  --save_video logs/busto_texto_360.mp4 \
  --wogui
```

## Resultados DreamGaussian

| Objeto | CLIP-Similarity | Tempo aproximado |
|---|---:|---:|
| Busto | 0.6493 | ~1m20s |
| Leão | 0.5339 | ~1m20s |
| Poste | 0.6510 | ~1m20s |
| Canhão | 0.6283 | ~1m20s |

## Resultados Zero123

O Zero123 foi executado separadamente usando `threestudio` com o checkpoint `zero123-xl.ckpt`, também em uma RTX 3060 12GB.

| Objeto | CLIP-Similarity | Tempo de treino | Teste |
|---|---:|---:|---:|
| Busto | 0.4103 | 6min50s | 17s |
| Leão | 0.4135 | 6min30s | 16s |
| Poste | 0.4698 | 6min16s | 16s |
| Canhão | 0.5838 | 6min26s | 17s |

## Interpretação dos resultados

O DreamGaussian apresentou maior CLIP-Similarity em todos os objetos avaliados.

O Zero123 conseguiu gerar malhas exportáveis, mas apresentou maior instabilidade visual, principalmente em regiões laterais e traseiras. Objetos finos ou com geometria alongada, como o poste, tiveram maior fragmentação.

O canhão foi o caso em que o Zero123 ficou mais próximo do DreamGaussian em CLIP-Similarity, possivelmente por ter geometria mais alongada e menos dependente de detalhes faciais ou estruturas verticais finas.

## Observações metodológicas

As imagens usadas são fotos reais, capturadas em ambiente não controlado. Isso cria diferenças em relação aos exemplos mais centralizados e sintéticos normalmente usados em modelos Image-to-3D.

Foi necessário aplicar pré-processamento para:

- remover o fundo;
- centralizar o objeto;
- gerar imagem RGBA;
- reduzir interferências do ambiente;
- corrigir problemas de orientação quando necessário.

## Limitações observadas

- Sombras reais podem ser confundidas com geometria.
- Regiões laterais e traseiras tendem a apresentar mais ruído.
- Objetos finos são mais difíceis de reconstruir.
- O CLIP-Similarity mede semelhança visual global, mas não captura totalmente problemas topológicos da malha.
- O Zero123 precisou de configuração reduzida para caber na RTX 3060 12GB.

## Arquivos grandes

Arquivos de saída como `.glb`, `.obj`, `.ply`, `.mp4` e texturas não são versionados neste repositório para evitar arquivos pesados no GitHub.

Esses arquivos devem ser disponibilizados separadamente, por exemplo via Google Drive ou YouTube, conforme solicitado na entrega final.

## Parar o container

Para parar o container:

```bash
docker compose down
```

## Citação

```bibtex
@article{tang2023dreamgaussian,
  title={DreamGaussian: Generative Gaussian Splatting for Efficient 3D Content Creation},
  author={Tang, Jiaxiang and Ren, Jiawei and Zhou, Hang and Liu, Ziwei and Zeng, Gang},
  journal={arXiv preprint arXiv:2309.16653},
  year={2023}
}
```

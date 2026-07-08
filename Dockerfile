# Usa a imagem oficial do PyTorch
FROM pytorch/pytorch:2.1.2-cuda11.8-cudnn8-devel

ENV DEBIAN_FRONTEND=noninteractive

# Instala dependências do SO
RUN apt-get update && apt-get install -y \
    git wget curl ninja-build build-essential \
    libgl1-mesa-glx libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# Clona o repositório
RUN git clone https://github.com/dreamgaussian/dreamgaussian.git .

# Instala as dependências (Aqui está a chave: removi o dearpygui e forcei as versões)
RUN pip install --no-cache-dir \
    "numpy<2" \
    einops plyfile huggingface_hub diffusers==0.24.0 accelerate \
    transformers==4.36.2 xatlas trimesh PyMCubes pymeshlab rembg[gpu,cli] omegaconf ninja \
    scipy matplotlib opencv-python

# Força o compilador a usar a arquitetura da sua 3060 (Ampere = 8.6)
ENV TORCH_CUDA_ARCH_LIST="8.6"

# Compila o Gaussian Splatting
RUN git clone --recursive https://github.com/ashawkey/diff-gaussian-rasterization && \
    pip install ./diff-gaussian-rasterization && \
    pip install ./simple-knn

# Instala bibliotecas da NVIDIA
RUN pip install --no-build-isolation git+https://github.com/NVlabs/nvdiffrast/ && \
    pip install git+https://github.com/ashawkey/kiuikit

# HACK para remover as chamadas da interface gráfica que quebram o código no Docker
RUN sed -i '/import dearpygui.dearpygui as dpg/d' main.py && \
    sed -i '/import dearpygui.dearpygui as dpg/d' main2.py && \
    sed -i 's/if opt.gui:/if False:/g' main.py && \
    sed -i 's/if opt.gui:/if False:/g' main2.py

CMD ["/bin/bash"]
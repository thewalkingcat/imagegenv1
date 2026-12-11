FROM runpod/worker-comfyui:5.10.0-base

RUN apt-get update \
    && apt-get install -y --no-install-recommends libjemalloc2 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && uv pip uninstall torch torchvision torchaudio \
    && uv pip install --no-cache \
         torch==2.11.0+cu130 torchvision==0.26.0+cu130 torchaudio==2.11.0+cu130 \
         --index-url https://download.pytorch.org/whl/cu130 \
    && sed -i 's|--disable-auto-launch --disable-metadata|--disable-auto-launch --disable-metadata --disable-dynamic-vram --disable-mmap --highvram|g' /start.sh \
    && printf 'runpod_worker_comfy:\n  base_path: /runpod-volume\n  checkpoints: models/checkpoints/\n  clip: models/clip/\n  text_encoders: models/text_encoders/\n  diffusion_models: models/diffusion_models/\n  unet: models/unet/\n  vae: models/vae/\n  upscale_models: models/upscale_models/\n  loras: models/loras/\n' > /comfyui/extra_model_paths.yaml

ENV PYTHONUNBUFFERED=1 \
    COMFY_LOG_LEVEL=INFO \
    HF_HUB_OFFLINE=1 \
    HF_DATASETS_OFFLINE=1 \
    DISABLE_TELEMETRY=1 \
    PYTORCH_CUDA_ALLOC_CONF="garbage_collection_threshold:0.9,max_split_size_mb:512" \
    LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libjemalloc.so.2

FROM runpod/worker-comfyui:5.10.0-base

ARG COMFYUI_VERSION=v0.49.0

RUN apt-get update \
    && apt-get install -y --no-install-recommends libjemalloc2 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && uv pip uninstall torch torchvision torchaudio \
    && uv pip install --no-cache \
         torch==2.11.0+cu130 torchvision==0.26.0+cu130 torchaudio==2.11.0+cu130 \
         --index-url https://download.pytorch.org/whl/cu130 \
    && git -C /comfyui fetch --depth 1 origin "refs/tags/${COMFYUI_VERSION}:refs/tags/${COMFYUI_VERSION}" \
    && git -C /comfyui checkout -f "${COMFYUI_VERSION}" \
    && grep -vE '^(torch|torchvision|torchaudio)([[:space:]]|$)' /comfyui/requirements.txt > /tmp/comfy-reqs.txt \
    && uv pip install --no-cache -r /tmp/comfy-reqs.txt \
    && rm -f /tmp/comfy-reqs.txt \
    && mkdir -p /comfyui/models/diffusion_models /comfyui/models/unet /comfyui/models/text_encoders /comfyui/models/clip /comfyui/models/vae /comfyui/models/upscale_models \
    && wget -nv -O /comfyui/models/diffusion_models/anima-turbo-v1.2_learned_int8mixed_rowwise.safetensors \
         "https://civitai.com/api/download/models/3505522" \
    && ln -sf /comfyui/models/diffusion_models/anima-turbo-v1.2_learned_int8mixed_rowwise.safetensors /comfyui/models/unet/anima-turbo-v1.2_learned_int8mixed_rowwise.safetensors \
    && wget -nv -O /comfyui/models/text_encoders/qwen_3_06b_base.safetensors \
         "https://huggingface.co/circlestone-labs/Anima/resolve/main/split_files/text_encoders/qwen_3_06b_base.safetensors" \
    && ln -sf /comfyui/models/text_encoders/qwen_3_06b_base.safetensors /comfyui/models/clip/qwen_3_06b_base.safetensors \
    && wget -nv -O /comfyui/models/vae/qwen_image_vae.safetensors \
         "https://huggingface.co/circlestone-labs/Anima/resolve/main/split_files/vae/qwen_image_vae.safetensors" \
    && wget -nv -O /comfyui/models/upscale_models/2x-AnimeSharpV4_Fast_RCAN_PU.safetensors \
         "https://huggingface.co/Kim2091/2x-AnimeSharpV4/resolve/main/2x-AnimeSharpV4_Fast_RCAN_PU.safetensors" \
    && sed -i 's|--disable-auto-launch --disable-metadata|--disable-auto-launch --disable-metadata --disable-dynamic-vram --disable-mmap --highvram|g' /start.sh

ENV PYTHONUNBUFFERED=1 \
    COMFY_LOG_LEVEL=INFO \
    HF_HUB_OFFLINE=1 \
    HF_DATASETS_OFFLINE=1 \
    DISABLE_TELEMETRY=1 \
    PYTORCH_CUDA_ALLOC_CONF="garbage_collection_threshold:0.9,max_split_size_mb:512" \
    LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libjemalloc.so.2

FROM runpod/worker-comfyui:5.10.0-base

ARG COMFYUI_VERSION=v0.48.0

RUN apt-get update \
    && apt-get install -y --no-install-recommends libjemalloc2 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && if [ -d /comfyui/.git ]; then \
         git -C /comfyui fetch --depth 1 origin "refs/tags/${COMFYUI_VERSION}:refs/tags/${COMFYUI_VERSION}" \
         && git -C /comfyui checkout -f "${COMFYUI_VERSION}"; \
       else \
         git clone --depth 1 --branch "${COMFYUI_VERSION}" https://github.com/Comfy-Org/ComfyUI.git /tmp/comfyui-src \
         && cp -a /comfyui/custom_nodes /tmp/comfyui-src/custom_nodes_bak 2>/dev/null || true \
         && rm -rf /comfyui \
         && mv /tmp/comfyui-src /comfyui \
         && if [ -d /comfyui/custom_nodes_bak ]; then \
              cp -rn /comfyui/custom_nodes_bak/* /comfyui/custom_nodes/ 2>/dev/null || true \
              && rm -rf /comfyui/custom_nodes_bak; \
            fi; \
       fi \
    && grep -vE '^(torch|torchvision|torchaudio)([[:space:]]|$)' /comfyui/requirements.txt > /tmp/comfy-reqs.txt \
    && uv pip install --no-cache -r /tmp/comfy-reqs.txt \
    && rm -f /tmp/comfy-reqs.txt \
    && python -c "import comfy.sd, comfy.supported_models" \
    && printf 'runpod_worker_comfy:\n  base_path: /runpod-volume\n  checkpoints: models/checkpoints/\n  clip: models/clip/\n  text_encoders: models/text_encoders/\n  diffusion_models: models/diffusion_models/\n  unet: models/unet/\n  vae: models/vae/\n  upscale_models: models/upscale_models/\n  loras: models/loras/\n' > /comfyui/extra_model_paths.yaml

ENV PYTHONUNBUFFERED=1 \
    HF_HUB_OFFLINE=1 \
    HF_DATASETS_OFFLINE=1 \
    DISABLE_TELEMETRY=1 \
    PYTORCH_CUDA_ALLOC_CONF="garbage_collection_threshold:0.9,max_split_size_mb:512" \
    LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libjemalloc.so.2

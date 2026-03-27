FROM vllm/vllm-openai:v0.18.0

# Install everything in ONE layer + cleanup
RUN apt-get update && apt-get install -y \
    git \
    curl \
    tini \
    && mkdir -p /usr/share/keyrings \
    && curl -fsSL https://pkg.cloudflare.com/cloudflare-public-v2.gpg \
        -o /usr/share/keyrings/cloudflare-public-v2.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/cloudflare-public-v2.gpg] https://pkg.cloudflare.com/cloudflared any main" \
        > /etc/apt/sources.list.d/cloudflared.list \
    && apt-get update \
    && apt-get install -y cloudflared \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*


RUN uv pip install --system vllm[audio]==0.18.0

# Install Python deps (stable version for caching)
RUN uv pip install --system \
    "transformers>=4.40.0"

# Copy entrypoint LAST (better caching)
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["tini", "--", "/entrypoint.sh"]

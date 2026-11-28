RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    openssh-server \
    python3 \
    sudo && \
    rm -rf /var/lib/apt/lists/*

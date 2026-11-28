FROM ubuntu:24.04

ARG TARGETARCH
ARG CADET_UID=1000
ARG CADET_GID=1000
ARG LAZY42_REF=a52a94f6885ecf48afd0c60b0713d9a4d5e94fac

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bear build-essential ca-certificates clang clang-format clangd curl fd-find \
        gdb git gzip less man-db manpages-dev ncurses-term openssh-client patch \
        python3-venv ripgrep tar unzip xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd

RUN set -eu; \
    case "$TARGETARCH" in \
      amd64) nvim_arch=x86_64; ts_arch=x64; \
        nvim_sha=160b69125defb16e60b283b69be112fd4850d67ac8f9a752328c20ad43ec34af; \
        ts_sha=9754a32800f0b970152782df177b4a47c711e34e651a7aceb384d8bd29fa136e ;; \
      arm64) nvim_arch=arm64; ts_arch=arm64; \
        nvim_sha=89024e7be2ef3c8f08e9c002b1eb3e3b36672ee44bd6343cf2d168d38b3736b2; \
        ts_sha=e339d6533b20830dd1666fe320aff85d301b3f59964a3836870b77f4827f9a17 ;; \
      *) echo "Arquitetura incompatível: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/neovim/neovim/releases/download/v0.12.0/nvim-linux-$nvim_arch.tar.gz" -o /tmp/nvim.tar.gz; \
    curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/v0.26.8/tree-sitter-linux-$ts_arch.gz" -o /tmp/tree-sitter.gz; \
    printf '%s  %s\n' "$nvim_sha" /tmp/nvim.tar.gz "$ts_sha" /tmp/tree-sitter.gz | sha256sum -c -; \
    mkdir -p /opt/nvim; \
    tar -xzf /tmp/nvim.tar.gz -C /opt/nvim --strip-components=1; \
    gzip -dc /tmp/tree-sitter.gz > /usr/local/bin/tree-sitter; \
    chmod +x /usr/local/bin/tree-sitter; \
    rm /tmp/nvim.tar.gz /tmp/tree-sitter.gz

RUN python3 -m venv /opt/42-tools \
    && /opt/42-tools/bin/pip install --no-cache-dir norminette c-formatter-42

ENV HOME=/home/cadet \
    LANG=C.UTF-8 \
    EDITOR=nvim \
    PATH="/opt/nvim/bin:/opt/42-tools/bin:$PATH"

COPY docker/configure-lazy42.py /usr/local/lib/configure-lazy42.py

RUN set -eu; \
    if getent passwd ubuntu >/dev/null; then userdel -r ubuntu; fi; \
    if [ "$CADET_UID" != 0 ]; then \
        group="$(getent group "$CADET_GID" | cut -d: -f1)"; \
        if [ -z "$group" ]; then groupadd -g "$CADET_GID" cadet; group=cadet; fi; \
        useradd -u "$CADET_UID" -g "$group" -d "$HOME" -s /bin/bash cadet; \
    fi; \
    install -d -o "$CADET_UID" -g "$CADET_GID" "$HOME" "$HOME/.config" "$HOME/.local"; \
    git init -q "$HOME/.config/nvim"; \
    git -C "$HOME/.config/nvim" fetch --depth=1 https://github.com/Solractys/lazy-42.git "$LAZY42_REF"; \
    git -C "$HOME/.config/nvim" checkout --detach FETCH_HEAD; \
    rm -rf "$HOME/.config/nvim/.git"; \
    python3 /usr/local/lib/configure-lazy42.py "$HOME/.config/nvim"; \
    chown -R "$CADET_UID:$CADET_GID" "$HOME"

RUN git config --global user.name $USER42

RUN git config --global user.email $MAIL42

USER ${CADET_UID}:${CADET_GID}
WORKDIR /workspace
CMD ["nvim"]

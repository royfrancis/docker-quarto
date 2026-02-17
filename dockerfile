FROM mambaorg/micromamba:1.5.10-noble

ARG QUARTO_VERSION=1.8.27
ARG TARGETARCH

USER root
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    wget \
    gfortran \
    libblas-dev \
    liblapack-dev \
    libopenblas-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libfontconfig1-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    libcairo2-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libgit2-dev \
    libicu-dev \
  && rm -rf /var/lib/apt/lists/*

RUN case "${TARGETARCH}" in \
      amd64) QUARTO_ARCH=amd64 ;; \
      arm64) QUARTO_ARCH=arm64 ;; \
      *) echo "Unsupported TARGETARCH: ${TARGETARCH}" && exit 1 ;; \
    esac \
  && wget -q -O /tmp/quarto.deb "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-${QUARTO_ARCH}.deb" \
  && apt-get update \
  && apt-get install -y --no-install-recommends /tmp/quarto.deb \
  && if [ "${QUARTO_ARCH}" = "amd64" ]; then quarto install tinytex; else echo "Skipping tinytex (unsupported on ${QUARTO_ARCH})."; fi \
  && quarto install chromium \
  && rm -f /tmp/quarto.deb \
  && rm -rf /var/lib/apt/lists/*

USER $MAMBA_USER
COPY --chown=$MAMBA_USER:$MAMBA_USER conda.yml /tmp/conda.yml
RUN micromamba install -y -n base -f /tmp/conda.yml \
  && micromamba install -y -n base conda-forge::procps-ng \
  && micromamba env export --name base --explicit > environment.lock \
  && echo ">> CONDA_LOCK_START" \
  && cat environment.lock \
  && echo "<< CONDA_LOCK_END" \
  && micromamba clean -a -y
USER root
ENV PATH="$MAMBA_ROOT_PREFIX/bin:$PATH"

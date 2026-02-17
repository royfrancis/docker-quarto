# docker-quarto ![docker](https://github.com/royfrancis/docker-quarto/workflows/docker/badge.svg)

A docker image with Conda (Micromamba), Quarto, R, Python and Jupyter installed. The image is built on top of the `mambaorg/micromamba` base image, which provides a minimal environment with Micromamba pre-installed.

This repository contains Dockerfile for building this image. Intel and ARM versions are built using GitHub Actions and pushed to GitHub Container Registry.

:warning: 3.6GB Size! TinyTex is skipped on ARM64 build.

## Usage

Pull latest image:

```bash
docker pull ghcr.io/royfrancis/quarto:latest
```

Run Jupyter Lab with current directory mounted:

```bash
docker run --rm -it \
	-p 8888:8888 \
	-v "$PWD":/work \
	-w /work \
	ghcr.io/royfrancis/quarto:latest \
	jupyter lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root
```

Render Quarto project from current directory:

```bash
docker run --rm -it \
	-v "$PWD":/work \
	-w /work \
	ghcr.io/royfrancis/quarto:latest \
	quarto render
```

## Build locally

```bash
# build for host architecture
docker buildx build --load -f dockerfile -t docker-quarto:latest .

# build intel image
docker buildx build --platform linux/amd64 --load -f dockerfile -t docker-quarto:latest .

# build arm image
docker buildx build --platform linux/arm64 --load -f dockerfile -t docker-quarto:latest .
```

---

2026 • Roy Francis

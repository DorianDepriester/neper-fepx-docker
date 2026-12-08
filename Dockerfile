FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV OMPI_ALLOW_RUN_AS_ROOT=1
ENV OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1

ARG NEPER_VERSION=v7.0.1
ARG FEPX_VERSION=v3.0.0

RUN rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        g++ \
        pkg-config \
        libgsl-dev \
        libgmsh-dev \
        cmake \
        make \
        wget \
        gfortran \
        libopenmpi-dev \
        povray \
        ca-certificates \
	python3 \
	python3-numpy \
	python3-pip \
	python3-scipy \
	povray \
	povray-includes \
    && apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt

# Neper 7.0.1 with Python API
RUN wget -q https://github.com/neperfepx/neper/archive/refs/tags/${NEPER_VERSION}.tar.gz && \
    tar -xzf ${NEPER_VERSION}.tar.gz && \
    cd neper-${NEPER_VERSION#v}/src/ && mkdir build && cd build && \
    cmake .. && make -j"$(nproc)" && make install && \
    pip install --no-cache-dir --break-system-packages /opt/neper-${NEPER_VERSION#v}/python && \
    cd /opt && rm -rf neper-${NEPER_VERSION#v} ${NEPER_VERSION}.tar.gz

# FEPX
RUN wget -q https://github.com/neperfepx/FEPX/archive/refs/tags/${FEPX_VERSION}.tar.gz && \
    tar -xzf ${FEPX_VERSION}.tar.gz && \
    cd FEPX-${FEPX_VERSION#v} && \
    cmake -S src -B build -DCMAKE_BUILD_TYPE=Release && \
    cmake --build build -j"$(nproc)" && cmake --install build && \
    cd /opt && rm -rf FEPX-${FEPX_VERSION#v} ${FEPX_VERSION}.tar.gz

WORKDIR /workspace
CMD ["bash"]

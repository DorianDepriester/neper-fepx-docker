FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV OMPI_ALLOW_RUN_AS_ROOT=1
ENV OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1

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

# Neper 7.0.1 (se lie à la bibliothèque Gmsh système)
RUN wget -q https://github.com/neperfepx/neper/archive/refs/tags/v7.0.1.tar.gz && \
    tar -xzf v7.0.1.tar.gz && \
    cd neper-7.0.1/src/ && mkdir build && cd build && \
    cmake .. && make -j"$(nproc)" && make install && \
    cd ../.. && \
    pip install --no-cache-dir --break-system-packages ./python && \
    cd /opt && rm -rf neper-7.0.1 v7.0.1.tar.gz

# FEPX 3.0.0
RUN wget -q https://github.com/neperfepx/FEPX/archive/refs/tags/v3.0.0.tar.gz && \
    tar -xzf v3.0.0.tar.gz && \
    cd FEPX-3.0.0 && \
    cmake -S src -B build -DCMAKE_BUILD_TYPE=Release && \
    cmake --build build -j"$(nproc)" && cmake --install build && \
    cd /opt && rm -rf FEPX-3.0.0 v3.0.0.tar.gz

WORKDIR /workspace
CMD ["bash"]

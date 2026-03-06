FROM ubuntu:24.04

RUN apt update && \
    DEBIAN_FRONTEND=noninteractive apt upgrade --yes && \
    DEBIAN_FRONTEND=noninteractive apt install --yes \
        curl \
        diffutils \
        file \
        git \
        jq \
        unzip \
        vim \
        zip

ENV USER=root PATH=/tmp/bin:$PATH

RUN git clone https://github.com/pantsbuild/example-python /tmp/example-python

COPY tools.pex-patch /tmp/
COPY patch-scie-pants.sh /tmp/
RUN curl --proto '=https' --tlsv1.2 -fsSL https://static.pantsbuild.org/setup/get-pants.sh | \
    bash -s -- --bin-dir /tmp/bin && \
    /tmp/patch-scie-pants.sh

WORKDIR /tmp/example-python
COPY .env .
COPY .pants.bootstrap .


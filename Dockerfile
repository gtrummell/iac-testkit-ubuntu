# Infrastructure-as-Code TestKit for Ubuntu
#
# VERSION: 26.04

# Pinned tools, copied from their official images
FROM hashicorp/terraform:1.17.3 AS terraform
FROM hashicorp/packer:1.16.3 AS packer
FROM hashicorp/vault:2.2.3 AS vault
FROM hashicorp/consul:2.1.1 AS consul
FROM docker:29.10.2-cli AS docker
FROM amazon/aws-cli:2.44.10 AS awscli
FROM ghcr.io/jqlang/jq:1.8.2 AS jq
FROM ghcr.io/astral-sh/uv:0.14.0 AS uv

FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive
# Ansible needs a UTF-8 locale
ENV LANG=C.UTF-8

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# hadolint ignore=DL3008
RUN apt-get update -qq && \
    apt-get full-upgrade -qq && \
    apt-get install -qq --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        gnupg \
        openssh-client \
        python3 \
        rsync \
        sudo \
        tzdata \
        unzip \
        wget && \
    rm -rf /var/lib/apt/lists/*

COPY --from=terraform /bin/terraform /usr/bin/terraform
COPY --from=packer /bin/packer /usr/bin/packer
COPY --from=vault /bin/vault /usr/bin/vault
COPY --from=consul /bin/consul /usr/bin/consul
COPY --from=jq /jq /usr/bin/jq
COPY --from=docker /usr/local/bin/docker /usr/bin/docker
COPY --from=docker /usr/local/libexec/docker/cli-plugins /usr/local/libexec/docker/cli-plugins
COPY --from=awscli /usr/local/aws-cli /usr/local/aws-cli

ADD --chmod=755 \
    --checksum=sha256:04b79f5f197917659f209fede8e5192e14ff1051f431ac87fe2232e11658c23a \
    https://github.com/gruntwork-io/terratest/releases/download/v1.0.1/terratest_log_parser_linux_amd64 \
    /usr/bin/terratest_log_parser

# Ansible and Molecule get their own Python, separate from the system one
COPY requirements.txt /opt/iac-testkit/requirements.txt
COPY --from=uv /uv /tmp/uv
RUN export UV_PYTHON_INSTALL_DIR=/opt/python UV_NO_CACHE=1 && \
    /tmp/uv venv -q --python 3.13 --managed-python /opt/iac-testkit/venv && \
    /tmp/uv pip install -q --python /opt/iac-testkit/venv -r /opt/iac-testkit/requirements.txt && \
    rm /tmp/uv && \
    ln -s /opt/iac-testkit/venv/bin/{ansible*,molecule,yamllint} /usr/local/bin/ && \
    ln -s /usr/bin/packer /usr/local/bin/packer && \
    ln -s /usr/local/aws-cli/v2/current/bin/aws /usr/local/bin/aws && \
    ln -s /usr/local/libexec/docker/cli-plugins/docker-compose /usr/local/bin/docker-compose && \
    ln -fs /usr/share/zoneinfo/Etc/UTC /etc/localtime

# Last on the path, so python3 is still the system Python
ENV PATH="$PATH:/opt/iac-testkit/venv/bin"

LABEL org.opencontainers.image.source="https://github.com/gtrummell/iac-testkit-ubuntu"

ENTRYPOINT [ "/bin/bash", "-c" ]

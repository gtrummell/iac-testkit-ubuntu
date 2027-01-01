Infrastructure-as-Code Test Kit
===============================

[![Build](https://github.com/gtrummell/iac-testkit-ubuntu/actions/workflows/build.yml/badge.svg)](https://github.com/gtrummell/iac-testkit-ubuntu/actions/workflows/build.yml)

This repository builds a Docker image for containerized testing of
Infrastructure-as-Code. It is based on Ubuntu 26.04 and includes:

- Ansible, ansible-lint, yamllint and Testinfra
- Molecule with the Docker driver
- Terraform, Packer, Vault and Consul
- Terratest's log parser
- Docker CLI with Compose and Buildx
- AWS CLI v2
- jq, git, gcc and make

Exact versions are pinned in the [Dockerfile](https://github.com/gtrummell/iac-testkit-ubuntu/blob/HEAD/Dockerfile) and
[requirements.txt](https://github.com/gtrummell/iac-testkit-ubuntu/blob/HEAD/requirements.txt).

Getting the image
-----------------

The same image is published in two places, for `linux/amd64`:

- `gtrummell/iac-testkit-ubuntu` on Docker Hub
- `ghcr.io/gtrummell/iac-testkit-ubuntu` on GitHub

Tags: `26.04`, `resolute`, `latest`

Using it
--------

The entrypoint is `bash -c`, so put the whole command in quotes.

### Ansible

```bash
docker run -it --rm -v /my/ansible/repo:/etc/ansible \
  gtrummell/iac-testkit-ubuntu:latest \
  "ansible-playbook /etc/ansible/my-playbook.yml"
```

### Molecule

Molecule starts its own containers, so it needs your Docker socket. This gives
the container full control of Docker on your machine.

```bash
docker run -it --rm -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$PWD:/work" -w /work \
  gtrummell/iac-testkit-ubuntu:latest "molecule test"
```

### Terraform

```bash
docker run -it --rm -v "$PWD:/work" -w /work \
  gtrummell/iac-testkit-ubuntu:latest "terraform init && terraform validate"
```

Building it
-----------

Run `make ci` to lint, build and test the image, or `make` to list all targets.
GitHub Actions does the same for every pull request, and publishes the image
when changes reach the default branch.

.PHONY: help build-image clean get-deps push-image test-dockerfile test-image ci cd
.DEFAULT_GOAL := help

# Self-documenting makefile compliments of François Zaninotto http://bit.ly/2PYuVj1

distro     := ubuntu
tags       := 26.04 resolute latest
base       := ubuntu:26.04
image      := iac-testkit-$(distro)
registries := docker.io/gtrummell ghcr.io/gtrummell

help:
	@echo "Make targets for IAC Test Kit:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

build-image: ## Build the IAC Test Kit from Dockerfile
	docker build . -t $(image):dev

clean: ## Remove the locally built image
	-docker rmi -f $(image):dev

get-deps: ## Pull the latest base image
	docker pull $(base)

push-image: ## Push the built image to Docker Hub and GitHub's registry
	@set -e; for registry in $(registries); do \
		for tag in $(tags); do \
			docker tag $(image):dev $$registry/$(image):$$tag; \
			docker push $$registry/$(image):$$tag; \
		done; \
	done

test-dockerfile: ## Lint the Dockerfile
	docker run -i --rm hadolint/hadolint:v2.19.0 < Dockerfile

test-image: ## Check that every tool in the built image runs
	docker run --rm -v "$(CURDIR)/tests:/tests:ro" $(image):dev /tests/smoke.sh

ci: get-deps test-dockerfile build-image test-image ## Build and test the image without pushing it

cd: ci push-image ## Build, test and push the image

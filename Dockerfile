ARG VER="1.2.0"
ARG TF_VER="1.17.2"

ARG BASE_REGISTRY="xpkg.upbound.io"
ARG BASE_REPO="upbound/provider-terraform"
ARG BASE_VER="v${VER}"
ARG BASE_VER_PFX=""
ARG BASE_IMG="${BASE_REGISTRY}/${BASE_REPO}:${BASE_VER_PFX}${BASE_VER}"

FROM alpine:3.24 AS terraform

ARG VER
ARG TF_VER
ARG BASE_IMG

RUN apk add --no-cache curl unzip \
 && cd /tmp \
 && curl -fsSLO "https://releases.hashicorp.com/terraform/${TF_VER}/terraform_${TF_VER}_linux_amd64.zip" \
 && curl -fsSLO "https://releases.hashicorp.com/terraform/${TF_VER}/terraform_${TF_VER}_SHA256SUMS" \
 && grep "_linux_amd64.zip" "terraform_${TF_VER}_SHA256SUMS" | sha256sum -c - \
 && unzip "terraform_${TF_VER}_linux_amd64.zip" terraform

FROM "${BASE_IMG}"

ARG TF_VER

COPY --from=terraform --chmod=0755 /tmp/terraform /usr/local/bin/terraform

ENV TERRAFORM_VERSION=${TF_VER}

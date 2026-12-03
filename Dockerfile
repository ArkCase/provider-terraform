ARG FIPS=""
ARG PROVIDER_VER="1.2.0"
ARG TF_VER="1.17"
ARG VER="${PROVIDER_VER}.${TF_VER//./}"

ARG BASE_REGISTRY="xpkg.upbound.io"
ARG BASE_REPO="upbound/provider-terraform"
ARG BASE_VER="v${PROVIDER_VER}"
ARG BASE_VER_PFX=""
ARG BASE_IMG="${BASE_REGISTRY}/${BASE_REPO}:${BASE_VER_PFX}${BASE_VER}"

ARG TF_REGISTRY="cgr.dev"
ARG TF_REPO="armedia.com/terraform"
ARG TF_VER_PFX="${BASE_VER_PFX}"
ARG TF_IMG="${TF_REGISTRY}/${TF_REPO}${FIPS}:${TF_VER_PFX}${TF_VER}"

FROM "${TF_IMG}" AS terraform

FROM "${BASE_IMG}"

ARG TF_VER

ENV TERRAFORM_VERSION=${TF_VER}
COPY --from=terraform --chmod=0755 /usr/bin/terraform /usr/local/bin/terraform

ARG FIPS=""
ARG CP_VER="1.2.0"
ARG TF_VER="1.17"
ARG VER="${CP_VER}.${TF_VER//./}"

ARG CP_REGISTRY="xpkg.upbound.io"
ARG CP_REPO="upbound/provider-terraform"
ARG CP_VER="v${CP_VER}"
ARG CP_IMG="${CP_REGISTRY}/${CP_REPO}:${CP_VER}"

ARG TF_REGISTRY="cgr.dev"
ARG TF_REPO="armedia.com/terraform"
ARG TF_IMG="${TF_REGISTRY}/${TF_REPO}${FIPS}:${TF_VER}"

FROM "${TF_IMG}" AS terraform

ARG CP_IMG

FROM "${CP_IMG}"

ARG TF_VER

ENV TERRAFORM_VERSION=${TF_VER}
COPY --from=terraform --chmod=0755 /usr/bin/terraform /usr/local/bin/terraform

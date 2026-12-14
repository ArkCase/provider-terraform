ARG FIPS=""
ARG CP_VER="1.2.0"
ARG TF_VER="1.17"
ARG KUBECTL_VER="1.35"
ARG VER="${CP_VER}.${TF_VER//./}"

ARG CG_REGISTRY="cgr.dev"

ARG TF_REGISTRY="${CG_REGISTRY}"
ARG TF_REPO="armedia.com/terraform"
ARG TF_IMG="${TF_REGISTRY}/${TF_REPO}${FIPS}:${TF_VER}"

ARG CP_REGISTRY="${CG_REGISTRY}"
ARG CP_REPO="armedia.com/crossplane-provider-terraform"
ARG CP_IMG="${CP_REGISTRY}/${CP_REPO}${FIPS}:${CP_VER}"

ARG KUBECTL_REGISTRY="${CG_REGISTRY}"
ARG KUBECTL_REPO="armedia.com/kubectl"
ARG KUBECTL_IMG="${KUBECTL_REGISTRY}/${KUBECTL_REPO}${FIPS}:${KUBECTL_VER}"

FROM "${TF_IMG}" AS terraform

ARG KUBECTL_IMG

FROM "${KUBECTL_IMG}" AS kubectl

ARG CP_IMG

FROM "${CP_IMG}"

#
# Add the updated Terraform executable
#
ARG TF_VER
ENV TERRAFORM_VERSION="${TF_VER}"
COPY --chmod=0755 --chown=root:root --from=terraform /usr/bin/terraform /usr/local/bin/terraform

#
# Add kubectl, necessary for some things
#
ARG KUBECTL_VER
ENV KUBECTL_VERSION="${KUBECTL_VER}"
COPY --chmod=0755 --chown=root:root --from=kubectl /usr/bin/kubectl /usr/local/bin/kubectl

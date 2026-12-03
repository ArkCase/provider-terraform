ARG FIPS=""
ARG CP_VER="1.2.0"
ARG TF_VER="1.17"
ARG VER="${CP_VER}.${TF_VER//./}"
ARG KC_VER="1.35"

ARG CG_REGISTRY="cgr.dev"
ARG CG_PREFIX="armedia.com"

ARG CP_REPO="${CG_PREFIX}/crossplane-provider-terraform"
ARG CP_IMG="${CG_REGISTRY}/${CP_REPO}${FIPS}:${CP_VER}"

ARG TF_REPO="${CG_PREFIX}/terraform"
ARG TF_IMG="${CG_REGISTRY}/${TF_REPO}${FIPS}:${TF_VER}"

ARG KC_REPO="${CG_PREFIX}/kubectl"
ARG KC_IMG="${CG_REGISTRY}/${KC_REPO}${FIPS}:${KC_VER}"

FROM "${TF_IMG}" AS terraform

ARG KC_IMG

FROM "${KC_IMG}" AS kubectl

ARG CP_IMG

FROM "${CP_IMG}"

#
# Add the updated terraform executable
#
ARG TF_VER
ENV TERRAFORM_VERSION=${TF_VER}
COPY --from=terraform --chmod=0755 /usr/bin/terraform /usr/local/bin/terraform

#
# Add the kubectl executable
#
ARG KC_VER
ENV KUBECTL_VERSION=${KC_VER}
COPY --from=kubectl --chmod=0755   /usr/bin/kubectl   /usr/local/bin/kubectl

#
# Add bash and coreutils to enable running scripts
#
USER 0
RUN apk --no-cache add bash coreutils
USER 65532

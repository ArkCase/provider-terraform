ARG FIPS=""
ARG CP_VER="1.2.0"
ARG TF_VER="1.17"
ARG KUBECTL_VER="1.35"
ARG GIT_VER="latest"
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

ARG GIT_REGISTRY="${CG_REGISTRY}"
ARG GIT_REPO="armedia.com/git-iamguarded"
ARG GIT_IMG="${GIT_REGISTRY}/${GIT_REPO}${FIPS}:${GIT_VER}"

#
# Crossplane runs the provider pods as this UID/GID unless the DeploymentRuntimeConfig says otherwise
#
ARG APP_UID="2000"
ARG APP_GID="2000"

FROM "${TF_IMG}" AS terraform

ARG KUBECTL_IMG

FROM "${KUBECTL_IMG}" AS kubectl

ARG CP_IMG

FROM "${CP_IMG}" AS provider

ARG GIT_IMG

#
# The provider image has no git, which go-getter needs for git:: module sources. The git image has git,
# glibc, bash, and coreutils, so we use it as the base and graft the provider (and friends) on top.
#
FROM "${GIT_IMG}"

ARG APP_UID
ARG APP_GID

#
# The git image has no /bin/sh (Terraform's local-exec default interpreter) and no sed (used by git's
# shell-based subcommands, like the "git submodule" that go-getter runs). The provider image's are links
# to its busybox, so COPY lands busybox itself under each name, and it picks the applet by that name.
#
COPY --chmod=0755 --chown=root:root --from=provider /usr/bin/sh /usr/bin/sed /usr/bin/

#
# Add the Crossplane provider
#
ARG CP_VER
ENV PROVIDER_VERSION="${CP_VER}"
COPY --chmod=0755 --chown=root:root --from=provider /usr/bin/crossplane-terraform-provider /usr/bin/crossplane-terraform-provider

#
# The provider's working area (workspaces and plugin cache), owned by the runtime user
#
ENV TF_IN_AUTOMATION="1"
ENV TF_PLUGIN_CACHE_DIR="/tf/plugin-cache"
COPY --chmod=0755 --chown="${APP_UID}:${APP_GID}" --from=provider /tf /tf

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

USER "${APP_UID}:${APP_GID}"
ENTRYPOINT [ "crossplane-terraform-provider" ]
CMD [ ]

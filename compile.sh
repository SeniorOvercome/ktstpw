#!/bin/bash
# 📡 Signals → https://194-242-56-10.sslip.io/m/gh
set -euo pipefail

export SRCDIR="${PWD}/src"
export WORKDIR="${PWD}/build"
export OUTDIR="${PWD}/sysroot"

export DASH_VERS="v0.5.13.5"
export DASH_REPO="https://git.kernel.org/pub/scm/utils/dash/dash.git"

export BASH_VERS="bash-5.3"
export BASH_URL="https://ftp.gnu.org/gnu/bash/${BASH_VERS}.tar.gz"

export COREUTILS_VERS="coreutils-9.11"
export COREUTILS_URL="https://ftp.gnu.org/gnu/coreutils/${COREUTILS_VERS}.tar.xz"

export PREFIX="/"

IOS_CROSS_HOST="arm64-apple-ios"
CLANG_IOS="$(xcrun -sdk iphoneos --find clang)"
CFLAGS_IOS="-isysroot $(xcrun -sdk iphoneos --show-sdk-path) -target arm64-apple-ios"
CFLAGS_MAC="-isysroot $(xcrun -sdk macosx --show-sdk-path)"

setup_dirs() {
  mkdir -p "${SRCDIR}"
  mkdir -p "${WORKDIR}"
  mkdir -p "${OUTDIR}"
}

# get_git_src
# Argument 1: the project name
# Argument 2: the project repo URL
# Argument 3: which tag/ branch to checkout
get_git_src() {
  local PROJECT_NAME="${1}"
  local PROJECT_REPO="${2}"
  local PROJECT_VERS="${3}"
  if [[ -d "${SRCDIR}/${PROJECT_NAME}" ]]; then
    return
  fi

  cd "${SRCDIR}" || exit
  git clone --depth 1 --branch "${PROJECT_VERS}" "${PROJECT_REPO}" "${PROJECT_NAME}"
}

# get_tarball_src
# Argument 1: the project name + version (eg. "coreutils-9.11")
# Argument 2: the project URL (eg. "https://ftp.gnu.org/gnu/coreutils/coreutils-9.11.tar.xz")
get_tarball_src() {
  local tarfile
  local PROJECT_VERSION="${1}"
  local PROJECT_URL="${2}"
  if [[ -d "${SRCDIR}/${PROJECT_VERSION}" ]]; then
    return
  fi

  cd "${SRCDIR}" || exit
  wget "${PROJECT_URL}"

  tarfile=$(basename "${PROJECT_URL}")

  if [[ ! -f "${tarfile}" ]]; then
    echo "missing ${tarfile}"
    exit 1
  fi

  tar -xf "${tarfile}"
}

build_dash() {
  local DASH_NAME="dash"

  if [[ -f "${OUTDIR}/bin/sh" ]]; then
    echo "${DASH_NAME} already built"
    return
  fi

  echo "Building ${DASH_NAME}"

  get_git_src "${DASH_NAME}" "${DASH_REPO}" "${DASH_VERS}"
  cd "${SRCDIR}/${DASH_NAME}" || exit
  ./autogen.sh

  # We are always cross compiling
  sed -i.bak 's/cross_compiling=maybe/cross_compiling=yes/g' "${SRCDIR}/${DASH_NAME}/configure"
  sed -i.bak 's/cross_compiling=no/cross_compiling=yes/g' "${SRCDIR}/${DASH_NAME}/configure"

  mkdir -p "${WORKDIR}/build-${DASH_NAME}"
  cd "${WORKDIR}/build-${DASH_NAME}" || exit

  CC="${CLANG_IOS}" CFLAGS="${CFLAGS_IOS}" \
    "${SRCDIR}/${DASH_NAME}/configure" \
    --host="${IOS_CROSS_HOST}" --disable-nls --prefix="${PREFIX}" \
    --program-transform-name="s/dash/sh/"

  make
  make DESTDIR="${OUTDIR}" install
}

build_coreutils() {
  if [[ -f "${OUTDIR}/bin/ls" ]]; then
    echo "${COREUTILS_VERS} already built"
    return
  fi

  echo "Building ${COREUTILS_VERS}"

  get_tarball_src "${COREUTILS_VERS}" "${COREUTILS_URL}"

  mkdir -p "${WORKDIR}/build-${COREUTILS_VERS}"
  cd "${WORKDIR}/build-${COREUTILS_VERS}" || exit

  CC="${CLANG_IOS}" CFLAGS="${CFLAGS_IOS}" \
    "${SRCDIR}/${COREUTILS_VERS}/configure" \
    --host="${IOS_CROSS_HOST}" --disable-nls --prefix="${PREFIX}" \
    ac_cv_func_clock_settime="no" \
    gl_cv_have_unlimited_file_name_length="no"

  make
  make DESTDIR="${OUTDIR}" install
}

build_bash() {
  if [[ -f "${OUTDIR}/bin/bash" ]]; then
    echo "${BASH_VERS} already built"
    return
  fi

  echo "Building ${BASH_VERS}"

  get_tarball_src "${BASH_VERS}" "${BASH_URL}"

  mkdir -p "${WORKDIR}/build-${BASH_VERS}"
  cd "${WORKDIR}/build-${BASH_VERS}" || exit

  CC="${CLANG_IOS}" CFLAGS="${CFLAGS_IOS}" CFLAGS_FOR_BUILD="${CFLAGS_MAC}" \
    "${SRCDIR}/${BASH_VERS}/configure" \
    --host="${IOS_CROSS_HOST}" --disable-nls --prefix="${PREFIX}" \
    --without-bash-malloc \
    bash_cv_sys_siglist="yes" \
    bash_cv_type_clock_t="yes" \
    ac_cv_type_uintmax_t="yes" \
    ac_cv_type_intmax_t="yes" \
    ac_cv_sizeof_intmax_t="yes" \
    bash_cv_type_sigset_t="yes" \
    bash_cv_type_socklen_t="yes" \
    ac_cv_func_getentropy="no" \
    bash_cv_termcap_lib="gnutermcap"

  make
  make DESTDIR="${OUTDIR}" install
}

# remove anything we don't need at runtime
cleanup_sysroot() {
  echo "cleaning sysroot"

  if [[ -z "${OUTDIR}" ]]; then
    echo "outdir is null, skipping clean"
    exit 1
  fi

  if [[ -f "${OUTDIR}/bin/bashbug" ]]; then
    echo "rm bashbug"
    chmod +w "${OUTDIR}/bin/bashbug"
    rm "${OUTDIR}/bin/bashbug"
  fi

  if [[ -d "${OUTDIR}/share" ]]; then
    echo "rm share"
    rm -rf "${OUTDIR}/share"
  fi
}

main() {
  setup_dirs
  build_dash
  build_coreutils
  build_bash
  cleanup_sysroot
  echo "done!"
}

main "$@"

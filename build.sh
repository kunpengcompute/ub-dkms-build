#!/bin/bash

SUPPORT_TYPE=("deb" "rpm")
SUPPORT_VENDOR=("v1" "t1")

PKG_TYPE=$1
VENDOR=$2
PKG_VERSION=$3
BUILD_DEVEL=0
KERNELVER=""
shift 3

ARCH=`uname -m`
ROOT_DIR=${PWD}
BUILD_DIR=${ROOT_DIR}/build
BUILD_TMP_DIR=${ROOT_DIR}/build/tmp
VENDOR_BUILD_DIR=${BUILD_DIR}/${VENDOR}
PKG_NAME=ub-os-component-dkms
SRC_PKG_NAME=${PKG_NAME}-${PKG_VERSION}

usage()
{
    echo "$1"
    echo "$0 <type> <vendor> <version> [--kernelver=xxx|--devel]"
    echo ""
    echo "Build dkms package"
    echo ""
    echo "  <type>        support: ${SUPPORT_TYPE[*]}"
    echo "  <vendor>      support: ${SUPPORT_VENDOR[*]}"
    echo "  <version>     the version of ub-os-component-dkms, build system will download tarball from"
    echo "                https://raw.gitcode.com/kunpengcompute/ub-os-component-dkms/archive/refs/heads/<version>.tar.gz"
    echo "                so, before build, developer should create a tag in "
    echo "                https://gitcode.com/kunpengcompute/ub-os-component-dkms"
    echo "--kernelver=xxx compile ub-os-component-dkms based on specified kernel version"
    echo "--devel         build the binary package and development package"

    exit 1
}

parse_param()
{
    while [[ $# -gt 0 ]]; do
        arg="$1"
        case "$arg" in
        --kernelver=*)
            KERNELVER="${arg#--kernelver=}"
            shift
            ;;
        --devel)
            BUILD_DEVEL=1
            shift
            ;;
        *)
            usage "Invalid param: $arg"
            ;;
        esac
    done
}

download_pkg()
{
    cd ${BUILD_TMP_DIR}

    pkg_url=https://raw.gitcode.com/kunpengcompute/ub-os-component-dkms/archive/refs/heads/${PKG_VERSION}.tar.gz
    wget ${pkg_url}
    if [ $? -ne 0 ]
    then
        echo "ERROR: Download fail, ${pkg_url}"
        exit 1
    fi
}

mk_dkms_conf()
{
    cp ${ROOT_DIR}/vendor/dkms_vendor_${VENDOR}.conf ${BUILD_TMP_DIR}/${SRC_PKG_NAME}/dkms.conf
    cat ${ROOT_DIR}/dkms_base.conf >> ${BUILD_TMP_DIR}/${SRC_PKG_NAME}/dkms.conf
    sed -i "s/PACKAGE_VERSION_NEED_TO_REPLACE/${PKG_VERSION}/g" ${BUILD_TMP_DIR}/${SRC_PKG_NAME}/dkms.conf
}

build_deb()
{
    tar -xf ${PKG_VERSION}.tar.gz
    mk_dkms_conf

    cp -r ${ROOT_DIR}/deb ${BUILD_TMP_DIR}/${SRC_PKG_NAME}/debian
    find ${BUILD_TMP_DIR}/${SRC_PKG_NAME}/debian -type f | xargs sed -i "s/PACKAGE_VERSION_NEED_TO_REPLACE/${PKG_VERSION}/g"

    cd ${BUILD_TMP_DIR}/${SRC_PKG_NAME}/
    dpkg-buildpackage -us -uc

    deb_f=`ls ${BUILD_TMP_DIR}/${PKG_NAME}_${PKG_VERSION}-*.deb`
    tar_f=`ls ${BUILD_TMP_DIR}/${PKG_NAME}_${PKG_VERSION}-*.tar.xz`
    if [ ! -f ${deb_f} -o ! ${tar_f} ]
    then
        echo "ERROR: Build fail, package not found"
        exit 1
    fi

    mv ${deb_f} ${VENDOR_BUILD_DIR}/binary/
    mv ${tar_f} ${VENDOR_BUILD_DIR}/source/
}

build_rpm()
{
    tar -xf ${PKG_VERSION}.tar.gz
    mk_dkms_conf
    tar -czf ${SRC_PKG_NAME}.tar.gz ${SRC_PKG_NAME}

    cp ${ROOT_DIR}/rpm/${PKG_NAME}.spec ${BUILD_TMP_DIR}/
    sed -i "s/PACKAGE_VERSION_NEED_TO_REPLACE/${PKG_VERSION}/g" ${BUILD_TMP_DIR}/${PKG_NAME}.spec
    mkdir -p /${USER}/rpmbuild/SOURCES/
    cp ${SRC_PKG_NAME}.tar.gz /${USER}/rpmbuild/SOURCES/

    rpmdefine=()
    [[ "${KERNELVER}" != "" ]] && rpmdefine+=(--define "kernelver ${KERNELVER}")
    [[ "${BUILD_DEVEL}" != "" ]] && rpmdefine+=(--define "with_devel 1")

    rpmbuild -ba ${BUILD_TMP_DIR}/${PKG_NAME}.spec "${rpmdefine[@]}"

    bin_rpm=`ls /${USER}/rpmbuild/RPMS/${ARCH}/${PKG_NAME}-${PKG_VERSION}-*.rpm | wc -l`
    src_rpm=`ls /${USER}/rpmbuild/SRPMS/${PKG_NAME}-${PKG_VERSION}-*.rpm | wc -l`
    if [ "${bin_rpm}" -eq 0 -o "${src_rpm}" -eq 0 ]
    then
        echo "ERROR: Build fail, package not found"
        exit 1
    fi

    cp /${USER}/rpmbuild/RPMS/${ARCH}/${PKG_NAME}-${PKG_VERSION}-*.rpm ${VENDOR_BUILD_DIR}/binary/
    if [ "${BUILD_DEVEL}" != "" ]
    then
        cp /${USER}/rpmbuild/RPMS/${ARCH}/${PKG_NAME}-bin-${PKG_VERSION}-*.rpm ${VENDOR_BUILD_DIR}/binary/
        cp /${USER}/rpmbuild/RPMS/${ARCH}/${PKG_NAME}-devel-${PKG_VERSION}-*.rpm ${VENDOR_BUILD_DIR}/binary/
    fi
    cp /${USER}/rpmbuild/SRPMS/${PKG_NAME}-${PKG_VERSION}-*.rpm ${VENDOR_BUILD_DIR}/source/
}

main()
{
    [[ " ${SUPPORT_TYPE[*]} " =~ " ${PKG_TYPE} " ]] || usage "Invalid <type>"
    [[ " ${SUPPORT_VENDOR[*]} " =~ " ${VENDOR} " ]] || usage "Invalid <vendor>"
    [[ "${PKG_VERSION}" == "" ]] && usage "Invalid <version>"
    parse_param "$@"

    rm -rf ${BUILD_DIR}
    mkdir ${BUILD_DIR}
    mkdir ${BUILD_TMP_DIR}
    mkdir ${VENDOR_BUILD_DIR}
    mkdir ${VENDOR_BUILD_DIR}/source
    mkdir ${VENDOR_BUILD_DIR}/binary

    download_pkg

    case ${PKG_TYPE} in
    deb)
        build_deb
        ;;
    rpm)
        build_rpm
        ;;
    *)
        sage "Invalid <type>"
        ;;
    esac
}

main "$@"

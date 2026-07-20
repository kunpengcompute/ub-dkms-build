#!/bin/bash

DKMS_ROOT=$1
PACKAGE_NAME=$2
PACKAGE_VERSION=$3

[[ "$DKMS_ROOT" == "" ]] && echo "ERROR:dkms build root is null" && exit 1
[[ "$PACKAGE_NAME" == "" ]] && echo "ERROR:package name is null" && exit 1
[[ "$PACKAGE_VERSION" == "" ]] && echo "ERROR:package version is null" && exit 1

DKMS_BUILD_ROOT=$DKMS_ROOT/$PACKAGE_NAME/$PACKAGE_VERSION/build
DEVEL_ROOT=/tmp/$PACKAGE_NAME-devel-$PACKAGE_VERSION

rm -rf $DEVEL_ROOT
mkdir -p $DEVEL_ROOT
cp -r $DKMS_BUILD_ROOT/include $DEVEL_ROOT
cp $DKMS_BUILD_ROOT/Module.symvers $DEVEL_ROOT

exit 0
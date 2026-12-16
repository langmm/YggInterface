#!/bin/sh
set -euo pipefail

if [ ! -n "${ENABLE_CXX:-}" ]; then
    ENABLE_CXX="ON"
fi
if [ ! -n "${ENABLE_Fortran:-}" ]; then
    ENABLE_Fortran="ON"
fi
if [ ! -n "${ENABLE_Python:-}" ]; then
    ENABLE_Python="OFF"
fi
if [ ! -n "${ENABLE_RMQ:-}" ]; then
    ENABLE_RMQ="OFF"
fi

if [ -n "${BUILD_DIR:-}" ]; then
    builddir="${BUILD_DIR}/build_speed"
else
    builddir="build_speed"
fi
if [ -d ${builddir} ]; then
    rm -rf ${builddir}
    mkdir ${builddir}
fi

cmake -S tests/speedtest -B ${builddir} -G Ninja \
      -D ENABLE_C:BOOL=$ENABLE_CXX \
      -D ENABLE_CXX:BOOL=$ENABLE_CXX \
      -D ENABLE_Fortran:BOOL=$ENABLE_Fortran \
      -D ENABLE_Python:BOOL=$ENABLE_Python \
      -D ENABLE_RMQ:BOOL=$ENABLE_RMQ \
      -D COMM:STRING=ALL \
      -D CMAKE_CXX_USE_RESPONSE_FILE_FOR_OBJECTS=1 \
      -D CMAKE_CXX_USE_RESPONSE_FILE_FOR_LIBRARIES=1 \
      -D CMAKE_CXX_RESPONSE_FILE_LINK_FLAG="@" \
      -D CMAKE_Fortran_USE_RESPONSE_FILE_FOR_OBJECTS=1 \
      -D CMAKE_Fortran_USE_RESPONSE_FILE_FOR_LIBRARIES=1 \
      -D CMAKE_Fortran_RESPONSE_FILE_LINK_FLAG="@" \
      -D CMAKE_NINJA_FORCE_RESPONSE_FILE=1

cmake --build ${builddir}
ctest --test-dir ${builddir} --output-on-failure -VV

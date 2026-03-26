# SPDX-License-Identifier: LGPL-2.1-only
# Copyright (c) 2026 Hiroyuki OYAMA

# Bundled Csound is pinned to the stable 6.18.1 release, whose host API
# version remains 6.0 across platforms.
set(TESTBENCH_CSOUND_API_VERSION "6.0")
include(${CMAKE_CURRENT_LIST_DIR}/csound_external.cmake)

testbench_set_model_namespace(csound_model)

add_library(csound_model INTERFACE)
target_include_directories(csound_model INTERFACE
    ${CMAKE_CURRENT_SOURCE_DIR}
)
set(CSOUND_MOOGLADDER_INPUT_DRIVE "23.4750606" CACHE STRING "Input pre-drive for the Csound moogladder wrapper")
target_compile_definitions(csound_model INTERFACE
    CSOUND_MOOGLADDER_INPUT_DRIVE=${CSOUND_MOOGLADDER_INPUT_DRIVE}
)

testbench_configure_csound_external(csound_model "${TESTBENCH_CSOUND_API_VERSION}")
target_compile_features(csound_model INTERFACE cxx_std_20)

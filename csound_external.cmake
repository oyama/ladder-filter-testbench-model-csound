# SPDX-License-Identifier: LGPL-2.1-only
# Copyright (c) 2026 Hiroyuki OYAMA

include(ExternalProject)

function(_testbench_csound_common_cmake_args out_var install_prefix)
    set(_args
        -DCMAKE_INSTALL_PREFIX=${install_prefix}
        -DBUILD_TESTS=OFF
        -DBUILD_UTILITIES=OFF
        -DBUILD_INSTALLER=OFF
        -DBUILD_STATIC_LIBRARY=OFF
        -DBUILD_CXX_INTERFACE=OFF
        -DBUILD_JAVA_INTERFACE=OFF
        -DBUILD_LUA_INTERFACE=OFF
        -DBUILD_CSBEATS=OFF
        -DCMAKE_DISABLE_FIND_PACKAGE_Java=TRUE
        -DCMAKE_DISABLE_FIND_PACKAGE_JNI=TRUE
        -DCMAKE_DISABLE_FIND_PACKAGE_SWIG=TRUE
        -DUSE_VCPKG=OFF
        -DLIBRARY_INSTALL_DIR=lib
    )

    if(APPLE)
        list(APPEND _args -DCS_FRAMEWORK_DEST=${install_prefix})
    endif()

    if(CMAKE_BUILD_TYPE)
        list(APPEND _args -DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE})
    endif()
    foreach(_var
        CMAKE_C_COMPILER
        CMAKE_CXX_COMPILER
        CMAKE_TOOLCHAIN_FILE
        CMAKE_PREFIX_PATH
        CMAKE_FIND_ROOT_PATH
        CMAKE_OSX_DEPLOYMENT_TARGET
        CMAKE_OSX_SYSROOT
        CMAKE_OSX_ARCHITECTURES)
        if(DEFINED ${_var} AND NOT "${${_var}}" STREQUAL "")
            list(APPEND _args -D${_var}=${${_var}})
        endif()
    endforeach()
    set(${out_var} "${_args}" PARENT_SCOPE)
endfunction()

function(_testbench_csound_install_layout out_prefix api_version install_prefix)
    if(APPLE)
        set(${out_prefix}_BUILD_TARGET "CsoundLib64" PARENT_SCOPE)
        set(${out_prefix}_LIBRARY_PATH
            "${install_prefix}/CsoundLib64.framework/CsoundLib64" PARENT_SCOPE)
        set(${out_prefix}_HEADER_DIR
            "${install_prefix}/CsoundLib64.framework/Headers" PARENT_SCOPE)
        set(${out_prefix}_PLUGIN_DIR
            "${install_prefix}/CsoundLib64.framework/Versions/${api_version}/Resources/Opcodes64" PARENT_SCOPE)
        set(${out_prefix}_BYPRODUCTS
            "${install_prefix}/CsoundLib64.framework/CsoundLib64" PARENT_SCOPE)
        set(${out_prefix}_IMPORTED_IMPLIB "" PARENT_SCOPE)
        set(${out_prefix}_RUNTIME_PATHS "${install_prefix}" PARENT_SCOPE)
    elseif(WIN32)
        set(${out_prefix}_BUILD_TARGET "csound64" PARENT_SCOPE)
        set(${out_prefix}_LIBRARY_PATH "${install_prefix}/bin/csound64.dll" PARENT_SCOPE)
        set(${out_prefix}_HEADER_DIR "${install_prefix}/include/csound" PARENT_SCOPE)
        set(${out_prefix}_PLUGIN_DIR "${install_prefix}/lib/csound/plugins64-${api_version}" PARENT_SCOPE)
        set(${out_prefix}_BYPRODUCTS
            "${install_prefix}/bin/csound64.dll;${install_prefix}/lib/csound64.lib" PARENT_SCOPE)
        set(${out_prefix}_IMPORTED_IMPLIB "${install_prefix}/lib/csound64.lib" PARENT_SCOPE)
        set(${out_prefix}_RUNTIME_PATHS
            "${install_prefix}/bin;${install_prefix}/lib" PARENT_SCOPE)
    else()
        set(${out_prefix}_BUILD_TARGET "csound64" PARENT_SCOPE)
        set(${out_prefix}_LIBRARY_PATH "${install_prefix}/lib/libcsound64.so" PARENT_SCOPE)
        set(${out_prefix}_HEADER_DIR "${install_prefix}/include/csound" PARENT_SCOPE)
        set(${out_prefix}_PLUGIN_DIR "${install_prefix}/lib/csound/plugins64-${api_version}" PARENT_SCOPE)
        set(${out_prefix}_BYPRODUCTS "${install_prefix}/lib/libcsound64.so" PARENT_SCOPE)
        set(${out_prefix}_IMPORTED_IMPLIB "" PARENT_SCOPE)
        set(${out_prefix}_RUNTIME_PATHS "${install_prefix}/lib" PARENT_SCOPE)
    endif()
endfunction()

function(_testbench_csound_stage_commands out_var api_version build_dir install_prefix)
    if(APPLE)
        set(_commands
            COMMAND ${CMAKE_COMMAND} -E rm -rf "${install_prefix}/CsoundLib64.framework"
            COMMAND ${CMAKE_COMMAND} -E copy_directory
                    "${build_dir}/CsoundLib64.framework"
                    "${install_prefix}/CsoundLib64.framework"
        )
    elseif(WIN32)
        set(_commands
            COMMAND ${CMAKE_COMMAND} -E make_directory "${install_prefix}/bin"
            COMMAND ${CMAKE_COMMAND} -E make_directory "${install_prefix}/lib"
            COMMAND ${CMAKE_COMMAND} -E make_directory "${install_prefix}/include/csound"
            COMMAND ${CMAKE_COMMAND} -E make_directory "${install_prefix}/lib/csound/plugins64-${api_version}"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                    "${build_dir}/csound64.dll"
                    "${install_prefix}/bin/csound64.dll"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                    "${build_dir}/csound64.lib"
                    "${install_prefix}/lib/csound64.lib"
            COMMAND ${CMAKE_COMMAND} -E copy_directory
                    "${build_dir}/include"
                    "${install_prefix}/include/csound"
            COMMAND ${CMAKE_COMMAND} -E copy_directory
                    "${CMAKE_CURRENT_SOURCE_DIR}/lib/Csound/include"
                    "${install_prefix}/include/csound"
        )
    else()
        set(_commands
            COMMAND ${CMAKE_COMMAND} -E make_directory "${install_prefix}/lib"
            COMMAND ${CMAKE_COMMAND} -E make_directory "${install_prefix}/include/csound"
            COMMAND ${CMAKE_COMMAND} -E make_directory "${install_prefix}/lib/csound/plugins64-${api_version}"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                    "${build_dir}/libcsound64.so"
                    "${install_prefix}/lib/libcsound64.so"
            COMMAND ${CMAKE_COMMAND} -E copy_directory
                    "${build_dir}/include"
                    "${install_prefix}/include/csound"
            COMMAND ${CMAKE_COMMAND} -E copy_directory
                    "${CMAKE_CURRENT_SOURCE_DIR}/lib/Csound/include"
                    "${install_prefix}/include/csound"
        )
    endif()
    set(${out_var} "${_commands}" PARENT_SCOPE)
endfunction()

function(_testbench_csound_setup_imported_target header_dir library_path imported_implib)
    if(TARGET Csound::Csound)
        return()
    endif()

    add_library(Csound::Csound SHARED IMPORTED GLOBAL)
    set_target_properties(Csound::Csound PROPERTIES
        IMPORTED_LOCATION "${library_path}"
        INTERFACE_INCLUDE_DIRECTORIES "${header_dir}"
    )
    if(NOT "${imported_implib}" STREQUAL "")
        set_target_properties(Csound::Csound PROPERTIES
            IMPORTED_IMPLIB "${imported_implib}"
        )
    endif()

    add_dependencies(Csound::Csound testbench_csound_external)
endfunction()

function(testbench_configure_csound_external namespace_target api_version)
    get_filename_component(_csound_source_dir "${CMAKE_CURRENT_SOURCE_DIR}/lib/Csound" ABSOLUTE)
    set(_csound_build_dir "${CMAKE_BINARY_DIR}/models/csound/_deps/csound-build")
    set(_csound_install_dir "${CMAKE_BINARY_DIR}/models/csound/_stage")

    _testbench_csound_common_cmake_args(_csound_cmake_args "${_csound_install_dir}")
    _testbench_csound_install_layout(_csound_layout "${api_version}" "${_csound_install_dir}")
    _testbench_csound_stage_commands(
        _csound_stage_commands
        "${api_version}"
        "${_csound_build_dir}"
        "${_csound_install_dir}"
    )

    ExternalProject_Add(testbench_csound_external
        SOURCE_DIR "${_csound_source_dir}"
        BINARY_DIR "${_csound_build_dir}"
        UPDATE_COMMAND ""
        PATCH_COMMAND ""
        INSTALL_DIR "${_csound_install_dir}"
        CMAKE_ARGS ${_csound_cmake_args}
        BUILD_COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR> --target ${_csound_layout_BUILD_TARGET}
        INSTALL_COMMAND ${_csound_stage_commands}
        BUILD_BYPRODUCTS ${_csound_layout_BYPRODUCTS}
        LOG_CONFIGURE ON
        LOG_BUILD ON
        LOG_INSTALL ON
        LOG_OUTPUT_ON_FAILURE ON
    )

    _testbench_csound_setup_imported_target(
        "${_csound_layout_HEADER_DIR}"
        "${_csound_layout_LIBRARY_PATH}"
        "${_csound_layout_IMPORTED_IMPLIB}"
    )
    testbench_append_runtime_paths(${_csound_layout_RUNTIME_PATHS})

    target_link_libraries("${namespace_target}" INTERFACE Csound::Csound)
endfunction()

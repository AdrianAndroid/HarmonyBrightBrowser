cmake_minimum_required(VERSION 3.6.0)
project(harmonybright_native)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Browser downloads use a private native transport. Keep the third-party
# targets separate from the existing ad-block bridge and disable unused curl
# protocols/programs so the HAP only carries the browser-facing core.
set(MBEDTLS_AS_SUBPROJECT ON CACHE BOOL "" FORCE)
set(ENABLE_PROGRAMS OFF CACHE BOOL "" FORCE)
set(ENABLE_TESTING OFF CACHE BOOL "" FORCE)
set(DISABLE_PACKAGE_CONFIG_AND_INSTALL ON CACHE BOOL "" FORCE)
set(GEN_FILES OFF CACHE BOOL "" FORCE)
set(USE_STATIC_MBEDTLS_LIBRARY ON CACHE BOOL "" FORCE)
set(USE_SHARED_MBEDTLS_LIBRARY OFF CACHE BOOL "" FORCE)
add_subdirectory(third_party/mbedtls mbedtls EXCLUDE_FROM_ALL)

# DevEco's OHOS Clang injects --gcc-toolchain even though the OHOS driver does
# not consume it. Mbed TLS treats that benign diagnostic as an error, so keep
# the warning exception local to the vendored crypto targets.
foreach(AIRA_MBEDTLS_TARGET mbedcrypto mbedx509 mbedtls everest p256m)
  if(TARGET ${AIRA_MBEDTLS_TARGET})
    target_compile_options(${AIRA_MBEDTLS_TARGET} PRIVATE -Wno-error=unused-command-line-argument)
  endif()
endforeach()

set(MBEDTLS_INCLUDE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/third_party/mbedtls/include" CACHE PATH "" FORCE)
set(MBEDTLS_LIBRARY "MbedTLS::mbedtls" CACHE STRING "" FORCE)
set(MBEDX509_LIBRARY "MbedTLS::mbedx509" CACHE STRING "" FORCE)
set(MBEDCRYPTO_LIBRARY "MbedTLS::mbedcrypto" CACHE STRING "" FORCE)
set(MBEDTLS_LIBRARIES "MbedTLS::mbedtls;MbedTLS::mbedx509;MbedTLS::mbedcrypto" CACHE STRING "" FORCE)

set(BUILD_CURL_EXE OFF CACHE BOOL "" FORCE)
set(BUILD_LIBCURL_DOCS OFF CACHE BOOL "" FORCE)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(BUILD_STATIC_LIBS ON CACHE BOOL "" FORCE)
set(BUILD_STATIC_CURL ON CACHE BOOL "" FORCE)
set(CURL_DISABLE_INSTALL ON CACHE BOOL "" FORCE)
set(CURL_ENABLE_EXPORT_TARGET OFF CACHE BOOL "" FORCE)
set(CURL_DISABLE_TESTS ON CACHE BOOL "" FORCE)
set(ENABLE_CURL_MANUAL OFF CACHE BOOL "" FORCE)
set(HTTP_ONLY ON CACHE BOOL "" FORCE)
set(CURL_ENABLE_SSL ON CACHE BOOL "" FORCE)
set(CURL_USE_MBEDTLS ON CACHE BOOL "" FORCE)
set(CURL_USE_OPENSSL OFF CACHE BOOL "" FORCE)
set(CURL_USE_LIBPSL OFF CACHE BOOL "" FORCE)
set(CURL_USE_LIBSSH2 OFF CACHE BOOL "" FORCE)
set(CURL_USE_LIBSSH OFF CACHE BOOL "" FORCE)
set(CURL_ZLIB OFF CACHE BOOL "" FORCE)
set(CURL_BROTLI OFF CACHE BOOL "" FORCE)
set(CURL_ZSTD OFF CACHE BOOL "" FORCE)
set(ENABLE_THREADED_RESOLVER OFF CACHE BOOL "" FORCE)
add_subdirectory(third_party/curl curl EXCLUDE_FROM_ALL)
if(TARGET libcurl_static)
  target_compile_options(libcurl_static PRIVATE -Wno-error=unused-command-line-argument)
endif()

add_library(aira_download SHARED download_napi.cpp download_core.cpp download_hls.cpp socks5_relay.cpp)
target_include_directories(aira_download PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/curl/include"
  "${CMAKE_CURRENT_BINARY_DIR}/curl/include"
)
target_compile_definitions(aira_download PRIVATE CURL_STATICLIB)
# Bind the vendored curl and TLS implementations inside this DSO when system HTTP is loaded too.
set_property(TARGET aira_download APPEND_STRING PROPERTY LINK_FLAGS " -Wl,--exclude-libs,ALL")
target_link_libraries(aira_download PRIVATE
  libcurl_static
  MbedTLS::mbedtls
  MbedTLS::mbedx509
  MbedTLS::mbedcrypto
  libace_napi.z.so
)

add_library(aira_http_trace SHARED http_crash_trace.cpp http_trace_journal.cpp)
target_link_libraries(aira_http_trace PRIVATE libace_napi.z.so libhiappevent_ndk.z.so)

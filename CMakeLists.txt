cmake_minimum_required(VERSION 3.20)
project(NovaScene VERSION 4.0.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
option(NOVA_BUILD_TESTS "Build tests" ON)
# Metal is the default backend on macOS (4.0.0). Set NOVA_USE_METAL=OFF to
# force the original OpenGL-only build. On non-Apple platforms there is no
# Metal, so this option is ignored and the GL backend is always used.
option(NOVA_USE_METAL "Build the Metal backend (macOS default)" ON)

find_package(PkgConfig QUIET)
find_package(SDL2 CONFIG QUIET)
if(TARGET SDL2::SDL2)
  set(NOVA_SDL_TARGET SDL2::SDL2)
elseif(PkgConfig_FOUND)
  pkg_check_modules(SDL2 REQUIRED IMPORTED_TARGET sdl2)
  set(NOVA_SDL_TARGET PkgConfig::SDL2)
else()
  message(FATAL_ERROR "SDL2 not found. macOS: brew install sdl2 libopenmpt cmake")
endif()

if(PkgConfig_FOUND)
  pkg_check_modules(OPENMPT QUIET IMPORTED_TARGET libopenmpt)
endif()
if(TARGET PkgConfig::OPENMPT)
  set(NOVA_OPENMPT_TARGET PkgConfig::OPENMPT)
else()
  find_path(OPENMPT_INCLUDE_DIR libopenmpt/libopenmpt.h HINTS /opt/homebrew/include /usr/local/include)
  find_library(OPENMPT_LIBRARY NAMES openmpt HINTS /opt/homebrew/lib /usr/local/lib)
  if(NOT OPENMPT_INCLUDE_DIR OR NOT OPENMPT_LIBRARY)
    message(FATAL_ERROR "libopenmpt not found. macOS: brew install libopenmpt pkg-config")
  endif()
  add_library(nova_openmpt UNKNOWN IMPORTED)
  set_target_properties(nova_openmpt PROPERTIES IMPORTED_LOCATION "${OPENMPT_LIBRARY}" INTERFACE_INCLUDE_DIRECTORIES "${OPENMPT_INCLUDE_DIR}")
  set(NOVA_OPENMPT_TARGET nova_openmpt)
endif()

if(APPLE)
  find_library(OPENGL_FRAMEWORK OpenGL REQUIRED)
  set(NOVA_APP_TYPE MACOSX_BUNDLE)
else()
  find_package(OpenGL REQUIRED)
endif()

# ---- Metal backend (macOS 4.0.0 default) ---------------------------------
# Compile the MSL sources (metal/*.metal) into a single .metallib with the
# system `xcrun -sdk macosx metal` tool, and link the Metal + MetalKit + Cocoa
# frameworks. The MSL is bundled into one NovaScene.metal (#include of the
# individual files) so a single -c compile produces one library.
if(NOVA_METAL)
  find_program(XCRUN xcrun REQUIRED)
  set(NOVA_MSL_SRC "${CMAKE_BINARY_DIR}/NovaScene.metal")
  set(NOVA_METALLIB "${CMAKE_BINARY_DIR}/NovaScene.metallib")
  file(WRITE "${NOVA_MSL_SRC}"
"#include \"${CMAKE_SOURCE_DIR}/metal/novaVertex.metal\"\n"
"#include \"${CMAKE_SOURCE_DIR}/metal/nova.metal\"\n"
"#include \"${CMAKE_SOURCE_DIR}/metal/bloom.metal\"\n"
"#include \"${CMAKE_SOURCE_DIR}/metal/post.metal\"\n"
"#include \"${CMAKE_SOURCE_DIR}/metal/text.metal\"\n")
  add_custom_command(
    OUTPUT "${NOVA_METALLIB}"
    COMMAND ${CMAKE_COMMAND} -E env PATH="${CMAKE_COMMAND_PATH}"
      ${XCRUN} -sdk macosx metal "${NOVA_MSL_SRC}" -c -o "${NOVA_METALLIB}"
    DEPENDS "${NOVA_MSL_SRC}"
      "${CMAKE_SOURCE_DIR}/metal/novaVertex.metal"
      "${CMAKE_SOURCE_DIR}/metal/nova.metal"
      "${CMAKE_SOURCE_DIR}/metal/bloom.metal"
      "${CMAKE_SOURCE_DIR}/metal/post.metal"
      "${CMAKE_SOURCE_DIR}/metal/text.metal"
    COMMENT "Compiling MSL (NovaScene.metal) -> NovaScene.metallib"
    VERBATIM)
  add_custom_target(nova_metal ALL DEPENDS "${NOVA_METALLIB}")
  # The MetalRenderer expects NovaScene.metallib next to the running binary.
  if(NOT NOVA_APP_TYPE STREQUAL "MACOSX_BUNDLE")
    add_custom_command(TARGET nova POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${NOVA_METALLIB}" "$<TARGET_FILE_DIR:nova>/NovaScene.metallib")
  endif()
endif()

# Whether we build the Metal backend. On Apple it defaults ON (the 4.0.0
# default); elsewhere it's always OFF (no Metal). Force it off anywhere with
# NOVA_USE_METAL=OFF (the app then falls back to OpenGL via --gl).
set(NOVA_METAL ON)
if(NOT APPLE)
  set(NOVA_METAL OFF)
elseif(NOT NOVA_USE_METAL)
  set(NOVA_METAL OFF)
endif()
set(NOVA_APP_SOURCES src/main.cpp src/App.cpp src/Audio.cpp src/Renderer.cpp src/Timeline.cpp src/Sync.cpp src/Analyzer.cpp src/RendererFactory.cpp)
if(NOVA_METAL)
  list(APPEND NOVA_APP_SOURCES metal/MetalRenderer.cpp)
endif()

add_executable(nova ${NOVA_APP_TYPE}
  ${NOVA_APP_SOURCES}
)
target_include_directories(nova PRIVATE src metal)
target_compile_definitions(nova PRIVATE SDL_MAIN_HANDLED)
if(APPLE)
  target_compile_definitions(nova PRIVATE GL_SILENCE_DEPRECATION)
endif()
if(MSVC)
  target_compile_options(nova PRIVATE /W4 /permissive-)
else()
  target_compile_options(nova PRIVATE -Wall -Wextra -Wpedantic -Wconversion -Wshadow)
endif()
target_link_libraries(nova PRIVATE ${NOVA_SDL_TARGET} ${NOVA_OPENMPT_TARGET})
if(APPLE)
  target_link_libraries(nova PRIVATE ${OPENGL_FRAMEWORK} Metal MetalKit AppKit Cocoa)
  if(NOVA_METAL)
    add_dependencies(nova nova_metal)
  endif()
  set_target_properties(nova PROPERTIES
    OUTPUT_NAME "NovaScene"
    MACOSX_BUNDLE_BUNDLE_NAME "NovaScene"
    MACOSX_BUNDLE_GUI_IDENTIFIER "scene.novascene.demo"
    MACOSX_BUNDLE_BUNDLE_VERSION "${PROJECT_VERSION}"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "${PROJECT_VERSION}"
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_SOURCE_DIR}/macos/Info.plist.in"
    XCODE_ATTRIBUTE_CLANG_ENABLE_OBJC_ARC "YES"
    BUILD_RPATH "@executable_path/../Frameworks"
    INSTALL_RPATH "@executable_path/../Frameworks"
  )
  add_custom_command(TARGET nova POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources/shaders"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_SOURCE_DIR}/shaders" "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources/shaders"
    COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources/assets"
    VERBATIM)
  if(NOVA_METAL)
    # Ship the compiled MSL library next to the executable (Contents/MacOS) so
    # MetalRenderer can find NovaScene.metallib at runtime.
    add_custom_command(TARGET nova POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${NOVA_METALLIB}" "$<TARGET_BUNDLE_EXECUTABLE_DIR:nova>/NovaScene.metallib"
      COMMENT "Copying NovaScene.metallib into the bundle")
  endif()
  if(EXISTS "${CMAKE_SOURCE_DIR}/macos/NovaScene.icns")
    add_custom_command(TARGET nova POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/macos/NovaScene.icns" "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources/NovaScene.icns" VERBATIM)
  endif()
  if(EXISTS "${CMAKE_SOURCE_DIR}/assets/music.s3m")
    add_custom_command(TARGET nova POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/assets/music.s3m" "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources/assets/music.s3m" VERBATIM)
  endif()
  # Pre-rendered UBER logo cards for the opener (optional; the app falls back
  # to the shader-drawn wordmark if the pack is absent). Only the 1920x1080
  # cards are copied - the pack's large "original" PNGs (style moodboard /
  # mockup / cracking compositions) are NOT opener content and are skipped to
  # keep the bundle lean.
  if(EXISTS "${CMAKE_SOURCE_DIR}/UBER_Fullscreen_Logo_Pack")
    file(GLOB NOVA_LOGO_CARDS "${CMAKE_SOURCE_DIR}/UBER_Fullscreen_Logo_Pack/*_1920x1080.*")
    if(NOVA_LOGO_CARDS)
      add_custom_command(TARGET nova POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources/UBER_Fullscreen_Logo_Pack"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different ${NOVA_LOGO_CARDS} "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources/UBER_Fullscreen_Logo_Pack"
        COMMENT "Copying UBER logo cards into the bundle")
    endif()
  endif()
else()
  target_link_libraries(nova PRIVATE OpenGL::GL)
  add_custom_command(TARGET nova POST_BUILD COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/shaders $<TARGET_FILE_DIR:nova>/shaders)
  if(EXISTS ${CMAKE_SOURCE_DIR}/assets/music.s3m)
    add_custom_command(TARGET nova POST_BUILD COMMAND ${CMAKE_COMMAND} -E make_directory $<TARGET_FILE_DIR:nova>/assets COMMAND ${CMAKE_COMMAND} -E copy_if_different ${CMAKE_SOURCE_DIR}/assets/music.s3m $<TARGET_FILE_DIR:nova>/assets/music.s3m)
  endif()
  # Only the 1920x1080 cards (the pack's large "original" PNGs are skipped).
  if(EXISTS ${CMAKE_SOURCE_DIR}/UBER_Fullscreen_Logo_Pack)
    file(GLOB NOVA_LOGO_CARDS_L "${CMAKE_SOURCE_DIR}/UBER_Fullscreen_Logo_Pack/*_1920x1080.*")
    if(NOVA_LOGO_CARDS_L)
      add_custom_command(TARGET nova POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E make_directory $<TARGET_FILE_DIR:nova>/UBER_Fullscreen_Logo_Pack
        COMMAND ${CMAKE_COMMAND} -E copy_if_different ${NOVA_LOGO_CARDS_L} $<TARGET_FILE_DIR:nova>/UBER_Fullscreen_Logo_Pack)
    endif()
  endif()
endif()

install(TARGETS nova BUNDLE DESTINATION . RUNTIME DESTINATION bin)

if(NOVA_BUILD_TESTS)
  enable_testing()
  add_executable(core_tests tests/core_tests.cpp src/Timeline.cpp src/Sync.cpp)
  target_include_directories(core_tests PRIVATE src)
  if(NOT MSVC)
    target_compile_options(core_tests PRIVATE -Wall -Wextra -Wpedantic -Wconversion -Wshadow)
  endif()
  add_test(NAME core_tests COMMAND core_tests)
endif()

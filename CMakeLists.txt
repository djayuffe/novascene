cmake_minimum_required(VERSION 3.20)
project(NovaScene VERSION 2.5.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
option(NOVA_BUILD_TESTS "Build tests" ON)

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

add_executable(nova ${NOVA_APP_TYPE}
  src/main.cpp src/App.cpp src/Audio.cpp src/Renderer.cpp src/Timeline.cpp src/Sync.cpp src/Analyzer.cpp
)
target_include_directories(nova PRIVATE src)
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
  target_link_libraries(nova PRIVATE ${OPENGL_FRAMEWORK})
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

cmake_minimum_required(VERSION 3.20)
project(ShockScene VERSION 1.3.2 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
option(SHOCKSCENE_BUILD_TESTS "Build tests" ON)

find_package(PkgConfig QUIET)
find_package(SDL2 CONFIG QUIET)
if(TARGET SDL2::SDL2)
  set(SHOCKSCENE_SDL_TARGET SDL2::SDL2)
elseif(PkgConfig_FOUND)
  pkg_check_modules(SDL2 REQUIRED IMPORTED_TARGET sdl2)
  set(SHOCKSCENE_SDL_TARGET PkgConfig::SDL2)
else()
  message(FATAL_ERROR "SDL2 not found. macOS: brew install sdl2 libopenmpt cmake")
endif()

if(PkgConfig_FOUND)
  pkg_check_modules(OPENMPT QUIET IMPORTED_TARGET libopenmpt)
endif()
if(TARGET PkgConfig::OPENMPT)
  set(SHOCKSCENE_OPENMPT_TARGET PkgConfig::OPENMPT)
else()
  find_path(OPENMPT_INCLUDE_DIR libopenmpt/libopenmpt.h HINTS /opt/homebrew/include /usr/local/include)
  find_library(OPENMPT_LIBRARY NAMES openmpt HINTS /opt/homebrew/lib /usr/local/lib)
  if(NOT OPENMPT_INCLUDE_DIR OR NOT OPENMPT_LIBRARY)
    message(FATAL_ERROR "libopenmpt not found. macOS: brew install libopenmpt pkg-config")
  endif()
  add_library(shockscene_openmpt UNKNOWN IMPORTED)
  set_target_properties(shockscene_openmpt PROPERTIES IMPORTED_LOCATION "${OPENMPT_LIBRARY}" INTERFACE_INCLUDE_DIRECTORIES "${OPENMPT_INCLUDE_DIR}")
  set(SHOCKSCENE_OPENMPT_TARGET shockscene_openmpt)
endif()

if(APPLE)
  find_library(OPENGL_FRAMEWORK OpenGL REQUIRED)
  set(SHOCKSCENE_APP_TYPE MACOSX_BUNDLE)
else()
  find_package(OpenGL REQUIRED)
endif()

add_executable(shockscene ${SHOCKSCENE_APP_TYPE}
  src/main.cpp src/App.cpp src/Audio.cpp src/Renderer.cpp src/Timeline.cpp src/Sync.cpp src/Analyzer.cpp
)
target_include_directories(shockscene PRIVATE src)
target_compile_definitions(shockscene PRIVATE SDL_MAIN_HANDLED)
if(APPLE)
  target_compile_definitions(shockscene PRIVATE GL_SILENCE_DEPRECATION)
endif()
if(MSVC)
  target_compile_options(shockscene PRIVATE /W4 /permissive-)
else()
  target_compile_options(shockscene PRIVATE -Wall -Wextra -Wpedantic -Wconversion -Wshadow)
endif()
target_link_libraries(shockscene PRIVATE ${SHOCKSCENE_SDL_TARGET} ${SHOCKSCENE_OPENMPT_TARGET})
if(APPLE)
  target_link_libraries(shockscene PRIVATE ${OPENGL_FRAMEWORK})
  set_target_properties(shockscene PROPERTIES
    OUTPUT_NAME "ShockScene"
    MACOSX_BUNDLE_BUNDLE_NAME "ShockScene"
    MACOSX_BUNDLE_GUI_IDENTIFIER "scene.shockscene.demo"
    MACOSX_BUNDLE_BUNDLE_VERSION "${PROJECT_VERSION}"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "${PROJECT_VERSION}"
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_SOURCE_DIR}/macos/Info.plist.in"
    XCODE_ATTRIBUTE_CLANG_ENABLE_OBJC_ARC "YES"
    BUILD_RPATH "@executable_path/../Frameworks"
    INSTALL_RPATH "@executable_path/../Frameworks"
  )
  add_custom_command(TARGET shockscene POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_BUNDLE_CONTENT_DIR:shockscene>/Resources/shaders"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_SOURCE_DIR}/shaders" "$<TARGET_BUNDLE_CONTENT_DIR:shockscene>/Resources/shaders"
    COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_BUNDLE_CONTENT_DIR:shockscene>/Resources/assets"
    VERBATIM)
  if(EXISTS "${CMAKE_SOURCE_DIR}/macos/ShockScene.icns")
    add_custom_command(TARGET shockscene POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/macos/ShockScene.icns" "$<TARGET_BUNDLE_CONTENT_DIR:shockscene>/Resources/ShockScene.icns" VERBATIM)
  endif()
  if(EXISTS "${CMAKE_SOURCE_DIR}/assets/music.s3m")
    add_custom_command(TARGET shockscene POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/assets/music.s3m" "$<TARGET_BUNDLE_CONTENT_DIR:shockscene>/Resources/assets/music.s3m" VERBATIM)
  endif()
else()
  target_link_libraries(shockscene PRIVATE OpenGL::GL)
  add_custom_command(TARGET shockscene POST_BUILD COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/shaders $<TARGET_FILE_DIR:shockscene>/shaders)
  if(EXISTS ${CMAKE_SOURCE_DIR}/assets/music.s3m)
    add_custom_command(TARGET shockscene POST_BUILD COMMAND ${CMAKE_COMMAND} -E make_directory $<TARGET_FILE_DIR:shockscene>/assets COMMAND ${CMAKE_COMMAND} -E copy_if_different ${CMAKE_SOURCE_DIR}/assets/music.s3m $<TARGET_FILE_DIR:shockscene>/assets/music.s3m)
  endif()
endif()

install(TARGETS shockscene BUNDLE DESTINATION . RUNTIME DESTINATION bin)

if(SHOCKSCENE_BUILD_TESTS)
  enable_testing()
  add_executable(core_tests tests/core_tests.cpp src/Timeline.cpp src/Sync.cpp)
  target_include_directories(core_tests PRIVATE src)
  if(NOT MSVC)
    target_compile_options(core_tests PRIVATE -Wall -Wextra -Wpedantic -Wconversion -Wshadow)
  endif()
  add_test(NAME core_tests COMMAND core_tests)
endif()

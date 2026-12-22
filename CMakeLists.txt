cmake_minimum_required(VERSION 3.20)
project(NovaScene VERSION 5.3.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
option(NOVA_BUILD_TESTS "Build tests" ON)
option(NOVA_USE_METAL "Build the Metal backend (macOS)" ON)
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Release)
endif()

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

find_package(Threads REQUIRED)
set(NOVA_CORE src/Timeline.cpp src/Sync.cpp src/Spectrum.cpp src/FrameBuilder.cpp src/DemoMusic.cpp)
set(NOVA_WARN)
if(NOT MSVC)
  set(NOVA_WARN -Wall -Wextra -Wpedantic -Wconversion -Wshadow)
endif()

set(NOVA_METAL OFF)
if(APPLE AND NOVA_USE_METAL)
  set(NOVA_METAL ON)
  enable_language(OBJCXX)
  set(CMAKE_OBJCXX_STANDARD 20)
  set(CMAKE_OBJCXX_STANDARD_REQUIRED ON)
endif()

add_executable(nova ${NOVA_APP_TYPE} src/main.cpp src/App.cpp src/Audio.cpp src/Mixer.cpp src/Library.cpp src/LogoCards.cpp
  src/Renderer.cpp src/RendererFactory.cpp ${NOVA_CORE})
target_include_directories(nova PRIVATE src metal)
target_compile_definitions(nova PRIVATE SDL_MAIN_HANDLED)
target_compile_options(nova PRIVATE ${NOVA_WARN})
target_link_libraries(nova PRIVATE ${NOVA_SDL_TARGET} ${NOVA_OPENMPT_TARGET} Threads::Threads)
file(GLOB NOVA_LOGO_CARDS CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/UBER_Fullscreen_Logo_Pack/*_1920x1080.*")

if(NOVA_METAL)
  target_sources(nova PRIVATE metal/MetalRenderer.mm)
  set_source_files_properties(metal/MetalRenderer.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
  target_compile_definitions(nova PRIVATE NOVA_METAL=1)
  target_link_libraries(nova PRIVATE "-framework Metal" "-framework QuartzCore" "-framework Foundation")
  file(GLOB NOVA_MSL CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/metal/generated/*.metal")
  # The Metal compiler ships with Xcode, not with the Command Line Tools. Without
  # it the bundled MSL is compiled by the driver at launch instead.
  execute_process(COMMAND xcrun -sdk macosx metal --version RESULT_VARIABLE NOVA_NO_METALC OUTPUT_QUIET ERROR_QUIET)
  if(NOVA_NO_METALC EQUAL 0)
    set(NOVA_AIR)
    foreach(src ${NOVA_MSL})
      get_filename_component(n "${src}" NAME_WE)
      add_custom_command(OUTPUT "${CMAKE_BINARY_DIR}/${n}.air" DEPENDS "${src}" VERBATIM
        COMMAND xcrun -sdk macosx metal -std=macos-metal2.1 -O3 -ffast-math -c "${src}" -o "${CMAKE_BINARY_DIR}/${n}.air")
      list(APPEND NOVA_AIR "${CMAKE_BINARY_DIR}/${n}.air")
    endforeach()
    add_custom_command(OUTPUT "${CMAKE_BINARY_DIR}/NovaScene.metallib" DEPENDS ${NOVA_AIR} VERBATIM
      COMMAND xcrun -sdk macosx metallib ${NOVA_AIR} -o "${CMAKE_BINARY_DIR}/NovaScene.metallib")
    add_custom_target(nova_metal DEPENDS "${CMAKE_BINARY_DIR}/NovaScene.metallib")
    add_dependencies(nova nova_metal)
  else()
    message(STATUS "No Metal compiler found (needs Xcode): shaders will be compiled at launch")
  endif()
endif()

if(APPLE)
  target_compile_definitions(nova PRIVATE GL_SILENCE_DEPRECATION)
  target_link_libraries(nova PRIVATE ${OPENGL_FRAMEWORK})
  set_target_properties(nova PROPERTIES
    OUTPUT_NAME "NovaScene"
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_SOURCE_DIR}/macos/Info.plist.in"
    BUILD_WITH_INSTALL_RPATH OFF
    BUILD_RPATH "@executable_path/../Frameworks"
    INSTALL_RPATH "@executable_path/../Frameworks")
  set(NOVA_RES "$<TARGET_BUNDLE_CONTENT_DIR:nova>/Resources")
else()
  target_link_libraries(nova PRIVATE OpenGL::GL)
  set(NOVA_RES "$<TARGET_FILE_DIR:nova>")
endif()

# Resources: beside the binary on Linux, in Contents/Resources on macOS.
file(GLOB NOVA_GLSL CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/shaders/*")
add_custom_target(nova_resources ALL VERBATIM
  COMMAND ${CMAKE_COMMAND} -E make_directory "${NOVA_RES}/shaders" "${NOVA_RES}/assets"
  COMMAND ${CMAKE_COMMAND} -E copy_if_different ${NOVA_GLSL} "${NOVA_RES}/shaders")
add_dependencies(nova_resources nova)
if(NOVA_LOGO_CARDS)
  add_custom_command(TARGET nova_resources POST_BUILD VERBATIM
    COMMAND ${CMAKE_COMMAND} -E make_directory "${NOVA_RES}/UBER_Fullscreen_Logo_Pack"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different ${NOVA_LOGO_CARDS} "${NOVA_RES}/UBER_Fullscreen_Logo_Pack")
endif()
file(GLOB NOVA_MUSIC CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/assets/music/*.*")
list(FILTER NOVA_MUSIC EXCLUDE REGEX "\\.part$")
if(NOVA_MUSIC)
  add_custom_command(TARGET nova_resources POST_BUILD VERBATIM
    COMMAND ${CMAKE_COMMAND} -E make_directory "${NOVA_RES}/assets/music"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different ${NOVA_MUSIC} "${NOVA_RES}/assets/music")
endif()
if(APPLE AND EXISTS "${CMAKE_SOURCE_DIR}/macos/NovaScene.icns")
  add_custom_command(TARGET nova_resources POST_BUILD VERBATIM
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/macos/NovaScene.icns" "${NOVA_RES}/NovaScene.icns")
endif()
if(NOVA_METAL)
  add_custom_command(TARGET nova_resources POST_BUILD VERBATIM
    COMMAND ${CMAKE_COMMAND} -E make_directory "${NOVA_RES}/metal"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different ${NOVA_MSL} "${NOVA_RES}/metal")
  if(NOVA_NO_METALC EQUAL 0)
    add_custom_command(TARGET nova_resources POST_BUILD VERBATIM
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_BINARY_DIR}/NovaScene.metallib" "${NOVA_RES}/NovaScene.metallib")
  endif()
endif()

install(TARGETS nova BUNDLE DESTINATION . RUNTIME DESTINATION bin)

if(NOVA_BUILD_TESTS)
  enable_testing()
  add_executable(core_tests tests/core_tests.cpp ${NOVA_CORE})
  target_include_directories(core_tests PRIVATE src)
  target_compile_options(core_tests PRIVATE ${NOVA_WARN})
  target_link_libraries(core_tests PRIVATE Threads::Threads)
  add_test(NAME core_tests COMMAND core_tests)
  # Plays a generated S3M through the real SDL callback (dummy driver, no sound card needed).
  add_executable(audio_tests tests/audio_tests.cpp src/Audio.cpp src/Mixer.cpp src/Library.cpp ${NOVA_CORE})
  target_include_directories(audio_tests PRIVATE src)
  target_compile_definitions(audio_tests PRIVATE SDL_MAIN_HANDLED)
  target_compile_options(audio_tests PRIVATE ${NOVA_WARN})
  target_link_libraries(audio_tests PRIVATE ${NOVA_SDL_TARGET} ${NOVA_OPENMPT_TARGET} Threads::Threads)
  add_test(NAME audio_tests COMMAND audio_tests)
  set_tests_properties(audio_tests PROPERTIES ENVIRONMENT "SDL_AUDIODRIVER=dummy" TIMEOUT 60)
endif()

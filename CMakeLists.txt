# Wrapper around the pnpm/Tauri build.
#
#   cmake -B build                           configure (once)
#   cmake --build build                      build the desktop app
#   cmake --build build --target dev         run the app in development mode
#   cmake --build build --target liteparse   install the `lit` CLI
cmake_minimum_required(VERSION 3.20)
project(slide_book LANGUAGES NONE)

find_program(PNPM pnpm REQUIRED)
find_program(CARGO cargo REQUIRED HINTS "$ENV{HOME}/.cargo/bin")

add_custom_target(deps
  COMMAND "${PNPM}" install
  WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
  USES_TERMINAL VERBATIM)

add_custom_target(app ALL
  COMMAND "${PNPM}" tauri build
  WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
  USES_TERMINAL VERBATIM)
add_dependencies(app deps)

add_custom_target(dev
  COMMAND "${PNPM}" tauri dev
  WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
  USES_TERMINAL VERBATIM)
add_dependencies(dev deps)

add_custom_target(liteparse
  COMMAND "${CARGO}" install liteparse
  USES_TERMINAL VERBATIM)

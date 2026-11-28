cmake_minimum_required(VERSION 3.25)
set(CMAKE_OSX_DEPLOYMENT_TARGET 10.9 CACHE STRING "")
set(CMAKE_OSX_ARCHITECTURES x86_64 CACHE STRING "")
project(ProsperoUpdater LANGUAGES OBJC)
find_package(MavericksShipyard REQUIRED)
set(MAVERICKS_REQUIRE_APPLECLANG OFF)
include(Mavericks)
include(MavericksSparkle)
if(NOT PKG_VERSION MATCHES "-mavericks\\.[0-9]+$")
  message(FATAL_ERROR "PKG_VERSION must be <upstream>-mavericks.N")
endif()
if(NOT UPDATER_ICON OR NOT EXISTS "${UPDATER_ICON}")
  message(FATAL_ERROR "UPDATER_ICON must name Prospero's verified upstream icon")
endif()
mavericks_add_updater_app(
  PRODUCT prospero
  PRODUCT_NAME "Mavericks Prospero"
  ICON "${UPDATER_ICON}"
  VERSION "${PKG_VERSION}"
  CONFIRM_TITLE "Prospero for Mavericks updated"
  CONFIRM_BODY "Prospero was updated. The new version will open the next time you launch it.")


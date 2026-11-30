cmake_minimum_required(VERSION 3.16)

project(plasma-audio-device-switcher VERSION 1.1.3)

set(KF6_MIN_VERSION "6.0.0")

find_package(ECM ${KF6_MIN_VERSION} REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

# Before find_package(Plasma), which pulls in GNUInstallDirs
include(KDEInstallDirs)
include(KDECMakeSettings)

find_package(Plasma ${KF6_MIN_VERSION} REQUIRED)

add_subdirectory(package)

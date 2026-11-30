plasma_install_package(. io.github.natetronn.audiodeviceswitcher)

# List the QML files so IDEs show them as part of the project
file(GLOB QML_SRCS contents/ui/*.qml)
add_custom_target(QmlFiles ALL echo SOURCES ${QML_SRCS})

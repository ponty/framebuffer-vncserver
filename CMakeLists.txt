PROJECT(framebuffer-vncserver)
CMAKE_MINIMUM_REQUIRED(VERSION 2.6)


FILE(GLOB SOURCES src/*.c)
ADD_EXECUTABLE(framebuffer-vncserver ${SOURCES})
INSTALL(TARGETS framebuffer-vncserver RUNTIME DESTINATION bin)

# LIBVNC
find_library(LIBVNC NAMES libvncserver vncserver)
target_link_libraries(framebuffer-vncserver ${LIBVNC})


MESSAGE( STATUS "LIBVNC:         " ${LIBVNC} )


include(CPackConfig.cmake)

# Install helper script
install(PROGRAMS ${CMAKE_SOURCE_DIR}/framebuffer-vncserver.sh DESTINATION bin)

# Install systemd service file
install(FILES ${CMAKE_SOURCE_DIR}/framebuffer-vncserver.service DESTINATION /etc/systemd/system)

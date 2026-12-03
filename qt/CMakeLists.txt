cmake_minimum_required(VERSION 3.21)
project(measure LANGUAGES CXX)

find_package(Qt6 REQUIRED COMPONENTS Widgets Quick)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(hello-widgets widgets.cpp)
target_link_libraries(hello-widgets PRIVATE Qt6::Widgets)

qt_add_executable(hello-quick quick.cpp)
qt_add_qml_module(hello-quick URI Hello QML_FILES Main.qml)
target_link_libraries(hello-quick PRIVATE Qt6::Quick)

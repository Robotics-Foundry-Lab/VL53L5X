#!/bin/bash
set -e

git submodule update --init --recursive
./apply_patches.sh
vcs import < src/ros2.repos src
sudo apt-get update
rosdep update --rosdistro=$ROS_DISTRO
rosdep install --from-paths src --ignore-src -y --rosdistro=$ROS_DISTRO

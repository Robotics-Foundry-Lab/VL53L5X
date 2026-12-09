FROM althack/ros2:humble-dev 

# I2C access for the VL53L5CX: smbus2 and the pure Python port of ST's ultra lite driver
# (https://github.com/Abstract-Horizon/vl53l5cx_python, same commit as the submodule in
# src/tof_imager_ros/vl53l5cx_python). It is no ROS package, so colcon does not build it.
RUN pip3 install --no-cache-dir smbus2 \
    "git+https://github.com/Abstract-Horizon/vl53l5cx_python.git@b6bed0ad85061b97eac31a55743e649e13b7a2f1"

# Set up auto-source of workspace for ros user
ARG WORKSPACE
RUN echo "if [ -f ${WORKSPACE}/install/setup.bash ]; then source ${WORKSPACE}/install/setup.bash; fi" >> /home/ros/.bashrc

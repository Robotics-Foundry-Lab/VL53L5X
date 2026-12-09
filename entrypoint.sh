echo "Starting nodes"

source /workspace/install/setup.bash
# Lifecycle node: the launch file configures and activates it, then /pointcloud is published
# (PointCloud2, 8x8 points, sensor data QoS) while it has a subscriber.
exec ros2 launch tof_imager_ros tof_imager.launch.py \
    config_path:=/workspace/config/vl53l5cx_params.yaml \
    frame_id:="${TOF_FRAME_ID:-tof_frame}"

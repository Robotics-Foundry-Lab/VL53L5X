# VL53L5X (VL53L5CX ToF imager)

ROS 2 Humble container for the ST **VL53L5CX** 8x8 multizone time-of-flight sensor on the I2C bus of
the Jetson Orin Nano. It publishes the measured distances as a point cloud.

| | |
|---|---|
| Topic | `/pointcloud` (`sensor_msgs/PointCloud2`, 8x8 or 4x4 organized points, sensor data QoS) |
| Frame | `tof_frame` (change with `TOF_FRAME_ID`), `z` along the sensor's line of sight |
| Node | `/tof_imager`, a lifecycle node that the launch file configures and activates |
| Rate | up to 15 Hz at 8x8 and 60 Hz at 4x4. The sensor is read only while `/pointcloud` has a subscriber |

The node comes from the public repo [adityakamath/tof_imager_ros](https://github.com/adityakamath/tof_imager_ros)
(Apache-2.0). It is a git submodule in `src/tof_imager_ros`, pinned to a tested commit. It uses
[Abstract-Horizon/vl53l5cx_python](https://github.com/Abstract-Horizon/vl53l5cx_python), a pure Python
port of ST's ultra lite driver over `smbus2`, which the Dockerfile installs. Upstream always opens
`/dev/i2c-1` (Raspberry Pi), so
[`patches/tof_imager_ros-jetson.patch`](patches/tof_imager_ros-jetson.patch) adds the
`i2c_bus` and `i2c_address` parameters and publishes zones without a valid target as NaN. `apply_patches.sh` applies the patch, and `setup.sh` and
`build.sh` run it.

## Wiring

| Sensor | Jetson 40-pin header |
|---|---|
| VIN / 3V3 | pin 1 (3.3 V) |
| GND | pin 6 |
| SDA | pin 3 (`/dev/i2c-7`, `c250000.i2c`) |
| SCL | pin 5 |
| LPn | leave open, it has a pull-up on the breakout. Pull it low to switch the sensor off |

Check that the sensor answers:

```bash
i2cdetect -y -r 7        # 29 should be listed
# device ID 0xf0, revision 0x02 = VL53L5CX
i2ctransfer -y 7 w3@0x29 0x7f 0xff 0x00 && i2ctransfer -y 7 w2@0x29 0x00 0x00 r2; i2ctransfer -y 7 w3@0x29 0x7f 0xff 0x02
```

## Setup and build

Clone with the submodules (`git clone --recursive ...`, or `git submodule update --init --recursive`).
Then, in the dev container as user `ros` (VS Code: *Reopen in Container*, or `docker compose run`):

```bash
./setup.sh     # submodules, patch, rosdep
./build.sh
```

## Run

```bash
cd .devcontainer && docker compose up -d     # container vl53l5cx, runs entrypoint.sh
ros2 topic hz /pointcloud
```

The container needs `/dev/i2c-7` and the host group `i2c` (gid 116, see `group_add` in
`docker-compose.yml`). If the gid is different on another Jetson, look it up with
`getent group i2c`.

## Parameters

[`config/vl53l5cx_params.yaml`](config/vl53l5cx_params.yaml). Edits apply on the next container start, without a rebuild.

* `i2c_bus` (7), `i2c_address` (0x29)
* `resolution`: 4 or 8
* `mode`: 1 continuous, 3 autonomous
* `ranging_freq`: Hz, at most 15 at 8x8 and 60 at 4x4
* `timer_period`: longest polling period in seconds
* `valid_target_status` ([5, 9]): zones with another target status (no target, weak or unreliable signal) are published as NaN, which RViz does not draw

The frame is set by the environment variable `TOF_FRAME_ID` (default `tof_frame`). The robot's URDF
in `transformations` must contain a transform to this frame before the point cloud can be used in TF.

## Notes

* At startup the node uploads the sensor firmware (~84 kB) over I2C. This takes about 3 s at 400 kHz.
* Only the distance, target status and number of targets are read. The other outputs (ambient,
  signal, sigma, ...) stay off to keep each I2C read short.
* Zones that read 0–3 mm or 16383 mm with status 5 and a very strong signal see something touching the
  sensor's field of view (dirty lens, protective film, housing, cable). The status filter cannot remove them,
  because the sensor reports them as valid.

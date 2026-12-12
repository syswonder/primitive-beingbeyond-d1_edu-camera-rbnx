# primitive-beingbeyond-d1_edu-camera-rbnx

*[中文版](./README_CN.md)*

`robonix.primitive.beingbeyond.d1_edu.camera` — Robonix primitive for the BeingBeyond
**D1 EDU** USB stereo camera: exposes **one eye** as colour JPEG snapshots through the
standard camera contract. OpenCV/V4L2 based, with **no ROS backend**, no depth and
no intrinsics.

## Capabilities

| Contract | Transport | What it does |
|---|---|---|
| `robonix/primitive/camera/snapshot` | gRPC | return a fresh single-eye frame as a `sensor_msgs/Image` with `encoding="jpeg"` |

The device is opened at twice the configured width (side-by-side stereo) and drained
continuously in a background thread; `snapshot` returns the latest eye crop. The
header stamp is the host receive time, **not** the hardware exposure time. The
`frame_id` comes from the config and must match the chosen eye frame in the robot
URDF. Which physical side `left` / `right` maps to must be verified on the bench.

## Configuration

Fields, units, defaults and failure conditions are in `config.spec`. The essentials:

- `device` (default `auto`) — `auto` picks the single `/dev/v4l/by-id/*-video-index0`
  device and fails when more than one candidate exists; or an explicit `/dev/videoN`.
- `eye` (`left` | `right`, default `left`) — which physical eye is exposed.
- `width` / `height` / `fps` (default 640 / 480 / 30) — **per eye**; capture width is
  twice `width`.
- `fourcc` (default `MJPG`), `jpeg_quality` (default 85, 1–100).
- `frame_id` (default `camera`) — must match the URDF.
- `startup_timeout` (default 5 s) — fail init when no valid frame arrives.
- `max_frame_age` (default 1 s) — `snapshot` rejects stale frames.

## Dependencies and permissions

Fresh-machine setup (conda env `d1_edu_env` and pip dependencies) is centralized in
the deployment repo
[robot-beingbeyond-d1_edu](https://github.com/syswonder/robot-beingbeyond-d1_edu):
follow its README (Environment setup); this package's `scripts/build.sh` only locates that env.
The camera primitive does not use the BeingBeyond SDK.

- Python **3.10** with `opencv-python`, `numpy`, `grpcio` and `PyYAML`
  (pinned in the deployment repo's `requirements.txt`).
- Camera permissions: the user must have access to the V4L2 device (usually the
  `video` group).
- `scripts/build.sh` / `start.sh` default to
  `$HOME/miniconda3/envs/d1_edu_env/bin/python3`;
  override with `D1_CAMERA_PYTHON` (and `RBNX_BIN` for the `rbnx` binary).

## Build and run

```bash
bash scripts/build.sh      # dependency check + rbnx validate + codegen + compile check
bash scripts/start.sh      # or let rbnx boot start it from a deployment manifest
rbnx caps -v | grep camera # check the capability registered and the provider is ACTIVE
```

`on_shutdown` releases the capture device. There is no cleanup beyond that, so no
`scripts/stop.sh` is provided.

## Safety

- This package drives no actuator; the only failure modes are capture or encoding failures, which surface as gRPC errors from `snapshot` (stale frame, capture failure, JPEG encode failure).
- This camera provides colour single-eye images only: no depth, no point cloud, no
  calibrated intrinsics. Do not build metric 3-D pipelines on it without separate
  calibration.
- Changing eye, crop or resolution invalidates any hand-eye calibration made with
  the previous settings; re-verify after any change.

## Layout

```
package_manifest.yaml   config.spec   pyproject.toml
README.md   README_CN.md
scripts/{build.sh, start.sh}
d1_camera/{__init__.py, main.py, camera.py}
```

## License

MulanPSL-2.0

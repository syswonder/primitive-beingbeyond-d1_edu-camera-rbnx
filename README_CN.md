# primitive-beingbeyond-d1_edu-camera-rbnx

*[English](./README.md)*

`robonix.primitive.beingbeyond.d1_edu.camera` — BeingBeyond **D1 EDU** USB 双目相机
Robonix 原语：通过标准相机约定暴露**单眼**彩色 JPEG 快照。基于 OpenCV/V4L2，
**不依赖 ROS 后端**，无深度、无内参。

## 能力

| 约定 | 传输 | 作用 |
|---|---|---|
| `robonix/primitive/camera/snapshot` | gRPC | 返回一帧新鲜的单眼图像，`sensor_msgs/Image`，`encoding="jpeg"` |

设备按配置宽度的两倍打开（左右拼接双目），后台线程连续取帧；`snapshot` 返回最新
的单眼裁剪。header 时间戳是主机收到帧的时间，**不是**硬件曝光时间。`frame_id` 来自
配置，必须与机器人 URDF 中对应眼的坐标系一致。`left` / `right` 对应哪一侧物理眼
须在实台上核实。

## 配置

字段、单位、默认值和失败条件见 `config.spec`。要点：

- `device`（默认 `auto`）— `auto` 选唯一的 `/dev/v4l/by-id/*-video-index0` 设备，
  候选多于一个时报错；也可显式给 `/dev/videoN`。
- `eye`（`left` | `right`，默认 `left`）— 暴露哪一侧物理眼。
- `width` / `height` / `fps`（默认 640 / 480 / 30）— **单眼**值；采集宽度是
  `width` 的两倍。
- `fourcc`（默认 `MJPG`）、`jpeg_quality`（默认 85，1–100）。
- `frame_id`（默认 `camera`）— 必须与 URDF 一致。
- `startup_timeout`（默认 5 秒）— 等不到有效帧则 init 失败。
- `max_frame_age`（默认 1 秒）— `snapshot` 拒绝过期帧。

## 依赖与权限

全新机器的环境搭建（conda 环境 `d1_edu_env` 和 pip 依赖）统一在部署仓
[robot-beingbeyond-d1_edu](https://github.com/syswonder/robot-beingbeyond-d1_edu)
完成（见其 README"环境搭建"）；本仓的 `scripts/build.sh` 只负责找到该环境。
camera 原语不使用 BeingBeyond SDK。

- Python **3.10**，需要 `opencv-python`、`numpy`、`grpcio` 和 `PyYAML`
  （钉版见部署仓的 `requirements.txt`）。
- 相机权限：运行用户需能访问 V4L2 设备（通常是 `video` 组）。
- `scripts/build.sh` / `start.sh` 默认用 `$HOME/miniconda3/envs/d1_edu_env/bin/python3`；
  可用 `D1_CAMERA_PYTHON`（及 `RBNX_BIN`）覆盖。

## 构建与运行

```bash
bash scripts/build.sh      # 依赖检查 + rbnx validate + codegen + 编译检查
bash scripts/start.sh      # 或由部署清单经 rbnx boot 启动
rbnx caps -v | grep camera # 确认能力已注册、提供方为 ACTIVE
```

`on_shutdown` 释放采集设备。除此之外没有需要清理的资源，因此不提供 `scripts/stop.sh`。

## 安全

- 本包不控制任何执行器；故障模式只有采集或编码失败，会以 `snapshot` 的 gRPC 错误返回（帧过期、采集失败、JPEG 编码失败）。
- 本相机只提供单眼彩色图像：无深度、无点云、无标定内参。没有另行标定前，不要在
  上面搭建度量三维管线。
- 改动眼别、裁剪或分辨率会使既有手眼标定失效；任何改动后须重新验证。

## 目录结构

```
package_manifest.yaml   config.spec   pyproject.toml
README.md   README_CN.md
scripts/{build.sh, start.sh}
d1_camera/{__init__.py, main.py, camera.py}
```

## 许可证

MulanPSL-2.0

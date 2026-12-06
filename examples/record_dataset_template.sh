#!/usr/bin/env bash
# Template: record a teleoperated dataset with LeRobot.
# Replace every <placeholder> before running. Flag names follow recent
# LeRobot releases -- check `lerobot-record --help` for your version.
set -euo pipefail

lerobot-record \
  --robot.type=<robot_type> \              # e.g. so101_follower / your LeIsaac env id
  --robot.port=<port_or_env> \             # serial port (hardware) or env identifier (sim)
  --robot.id=<robot_instance_id> \
  --robot.cameras='{"top": {"type": "opencv", "index_or_path": 0, "width": 640, "height": 480, "fps": 30}, "wrist": {"type": "opencv", "index_or_path": 1, "width": 640, "height": 480, "fps": 30}}' \
  --teleop.type=<teleop_type> \            # e.g. so101_leader / keyboard / gamepad
  --teleop.port=<teleop_port> \
  --dataset.repo_id=<hf_user>/<task_name>-v1 \
  --dataset.num_episodes=50 \              # clean episodes for a first ACT run
  --dataset.episode_time_s=30 \            # cap per episode; keep tails short
  --dataset.reset_time_s=10 \
  --dataset.single_task="<one sentence: object, action, target>" \
  --display_data=true                      # watch streams while recording

# Notes:
# - Decide the task sentence BEFORE the session (see
#   notes/dataset-recording-checklist.md).
# - Delete failed episodes during the session, not after training.
# - For Isaac Sim / LeIsaac, the "robot" is the simulated environment;
#   the recording interface and dataset format stay the same.

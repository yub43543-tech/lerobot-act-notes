#!/usr/bin/env bash
# Template: train an ACT policy with LeRobot.
# Replace every <placeholder> before running. Flag names follow recent
# LeRobot releases -- check `lerobot-train --help` for your version.
set -euo pipefail

lerobot-train \
  --dataset.repo_id=<hf_user>/<task_name>-v1 \
  --policy.type=act \
  --policy.chunk_size=100 \          # actions per predicted chunk; at 30 FPS ~3.3 s of motion
  --policy.n_action_steps=100 \      # execute the full chunk before re-planning (with temporal ensembling)
  --policy.temporal_ensemble_coeff=0.01 \
  --batch_size=8 \                   # raise if GPU memory allows; keep epochs comparable across runs
  --steps=100000 \                   # starting point for ~50-episode single-task datasets
  --log_freq=200 \
  --save_freq=20000 \                # keep intermediate checkpoints: best is rarely the last
  --output_dir=outputs/train/<task_name>_act_v1 \
  --job_name=<task_name>_act_v1 \
  --policy.device=cuda \
  --wandb.enable=false               # set true if you track runs on W&B

# Starting-point rationale (from practice, not a promise):
# - chunk_size trades reactivity for smoothness: too small and motion
#   gets jittery; too large and the policy cannot react to a slipped
#   grasp. 100 @ 30 FPS is a sane first value for pick-and-place.
# - If training loss falls but rollouts fail in the same place every
#   time, the fix is almost never "more steps" -- it is more episodes
#   covering that state (see notes/dataset-recording-checklist.md).
# - Always evaluate an intermediate checkpoint too; with small datasets
#   the final checkpoint is often the most overfit one.

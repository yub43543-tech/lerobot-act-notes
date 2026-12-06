# LeRobot + ACT Notes — Imitation Learning for Robot Manipulation

Personal study and practice notes on **imitation learning with
[LeRobot](https://github.com/huggingface/lerobot) and the ACT
(Action Chunking with Transformers) policy**, built up while working on
a Smart Factory project involving mobile-robot navigation, RGB visual
perception and dual-arm grasping/coordinated manipulation, with
simulation work in NVIDIA Isaac Sim / Isaac Lab (via LeIsaac).

These are **learning notes, not research results**: commands are
templates with placeholders, checklists are what I actually verify
before recording or training, and pipeline notes record how the pieces
fit together and where things typically go wrong.

## Contents

| File | What it covers |
|------|----------------|
| [notes/dataset-recording-checklist.md](notes/dataset-recording-checklist.md) | Pre-flight checklist for teleoperation data collection: cameras, calibration, episode discipline, dataset hygiene |
| [notes/isaac-sim-leisaac-pipeline.md](notes/isaac-sim-leisaac-pipeline.md) | How Isaac Sim / Isaac Lab / LeIsaac / LeRobot connect: sim teleop → dataset → ACT training → evaluation |
| [examples/record_dataset_template.sh](examples/record_dataset_template.sh) | `lerobot-record` command template with annotated flags |
| [examples/train_act_template.sh](examples/train_act_template.sh) | `lerobot-train` ACT command template with the hyperparameters I start from and why |

## The workflow in one picture

```
teleoperate (real robot or Isaac Sim via LeIsaac)
      -> record episodes (LeRobotDataset: video + states + actions)
      -> inspect & clean dataset (drop failed episodes)
      -> train ACT policy (action chunking, temporal ensembling)
      -> evaluate in sim first, then on hardware
      -> collect failure cases -> add targeted episodes -> retrain
```

## Why ACT for this project

- Manipulation here is contact-rich and multi-stage (approach, align,
  grasp, transport, place); ACT's **action chunks** reduce the
  compounding-error problem of single-step behaviour cloning.
- Demonstrations are cheap to collect relative to RL samples, and the
  team already has teleoperation working — imitation fits the available
  data, not the other way round.
- Known limits I keep in mind: ACT cannot recover from states far
  outside the demonstration distribution, so dataset *coverage*
  (lighting, object poses, failure-adjacent states) matters more than
  raw episode count.

## 中文说明

本仓库是我在智能工厂项目（移动机器人导航 + RGB 视觉感知 + 双臂
抓取协同操作）过程中整理的 LeRobot 与 ACT 模仿学习学习笔记，
包括数据采集检查清单、Isaac Sim / LeIsaac 仿真到训练的管线说明，
以及带注释的录制与训练命令模板。内容为学习与实践记录，不构成
研究成果；命令均为带占位符的模板，使用前请对照 LeRobot 官方文档
核对当前版本参数。

## License

MIT

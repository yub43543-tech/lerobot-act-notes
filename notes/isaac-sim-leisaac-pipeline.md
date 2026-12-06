# Isaac Sim / LeIsaac → LeRobot → ACT Pipeline Notes

How the simulation stack connects to the imitation-learning stack in my
project work, and the seams where integration problems actually happen.

## Components and their roles

| Component | Role |
|-----------|------|
| **Isaac Sim** | Simulator: scene, physics, rendering, robot articulation |
| **Isaac Lab** | Task/environment framework on top of Isaac Sim (observations, actions, resets) |
| **LeIsaac** | Bridge that exposes Isaac Sim environments through LeRobot-style interfaces, so teleoperation and recording look the same as on hardware |
| **LeRobot** | Dataset format + recording (`lerobot-record`), training (`lerobot-train`), policy implementations (incl. ACT) |
| **ACT** | Policy: predicts action *chunks* from image + proprioception; temporal ensembling smooths execution |

## Data flow

```
Isaac Sim scene (robot + objects + cameras)
   |  LeIsaac environment wrapper
   v
teleoperation device input  --->  per-step (obs, action) pairs
   |  lerobot-record
   v
LeRobotDataset (parquet states/actions + mp4 camera streams)
   |  lerobot-train --policy.type=act
   v
ACT checkpoint
   |  evaluate: first inside the same Isaac Sim task,
   |  then sim variants (pose/lighting), then hardware
   v
failure cases -> targeted new episodes -> retrain
```

## Seams that bite (from practice)

1. **Coordinate frames.** Sim world frame, robot base frame and camera
   frame all differ; a policy trained on sim images learns *image-space*
   behaviour, so camera pose in sim must match the real rig as closely
   as possible, or the sim-to-real gap shows up first at grasp time.
2. **Action space mismatch.** Joint-position vs. end-effector control
   must be identical between recording and deployment. Mixing them
   produces a policy that outputs plausible-looking, wrong actions.
3. **Control frequency.** Record and train at the FPS the real loop
   will run (e.g. 30 FPS dataset, 30 Hz control). A chunk of 100
   actions means very different wall-clock behaviour at 10 Hz vs 50 Hz.
4. **Positional misalignment.** In simulation work I have hit cases
   where the robot and the target object are offset from where the
   perception module believes they are (spawn pose vs. perceived pose).
   Lesson recorded: verify the *actual* object pose from the simulator
   state against the perceived pose before blaming the policy — a
   constant offset is a calibration/spawn bug, not a learning problem.
5. **Reset distribution = training distribution.** If episodes always
   start from one object pose, the policy only works from that pose.
   Randomise resets during recording, within the task's real range.

## Sim-first evaluation discipline

- Never evaluate a fresh checkpoint on hardware first: run the Isaac
  Sim task, then pose/lighting variants, then hardware with a person
  ready at the e-stop.
- Track success rate per variant separately. One blended number hides
  exactly the failure mode you need more data for.

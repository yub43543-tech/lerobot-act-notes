# Dataset Recording Checklist — Teleoperation Data Collection

What I check before and during a LeRobot recording session. Most ACT
training failures I have hit traced back to something on this list, not
to the model.

## Before the session

- [ ] **Cameras**: every camera stream opens at the expected
      resolution/FPS; no auto-exposure hunting (lock exposure if the
      scene lighting allows); wrist and top cameras both in frame.
- [ ] **Frame alignment**: camera views actually cover the workspace
      the policy must see — especially the grasp target at the extremes
      of its pose range, not just at the centre.
- [ ] **Robot state**: joints zeroed/homed the same way as last session;
      gripper open/close limits verified by hand.
- [ ] **Teleop latency**: move the leader arm and watch the follower —
      visible lag or jitter now becomes "expert noise" in the data.
- [ ] **Storage**: enough disk for the planned episodes
      (video adds up fast); dataset repo name decided *before*
      recording, following `user/task-vN` naming.
- [ ] **Task definition written down**: one sentence — start state,
      success condition, what counts as a failed episode. If it is not
      written, operators drift mid-session and the data mixes tasks.

## During the session

- [ ] **Consistent strategy**: demonstrate the *same* grasp approach
      every episode. Two operators with two styles = two policies'
      worth of conflicting data in one dataset.
- [ ] **Vary the conditions, not the strategy**: object pose, position
      in the workspace, lighting where safe — coverage of states is
      what generalisation is made of.
- [ ] **Failed episodes**: stop, reset, and delete/flag them
      immediately. "Almost succeeded" episodes teach almost-grasping.
- [ ] **Pace**: keep demonstration speed close to the speed the policy
      will run at; very slow demos produce a policy that creeps.
- [ ] **Episode length discipline**: start recording from a consistent
      home pose and stop shortly after task completion — long idle
      tails teach the policy to wait.
- [ ] **Count as you go**: for a single-task ACT policy I aim for
      50+ clean episodes before the first training run, then add data
      targeted at observed failure modes rather than bulk-recording.

## After the session

- [ ] Visualise a few episodes (video + action plots) and confirm
      actions/states are synchronised — an off-by-one frame offset is
      invisible in the file list and fatal in training.
- [ ] Check the dataset statistics (action range, episode lengths);
      a stuck joint or a never-used gripper shows up here immediately.
- [ ] Note anything unusual about the session in the dataset card
      (lighting change, different operator, hardware swap). Future-you
      debugging a bad policy will ask exactly these questions.

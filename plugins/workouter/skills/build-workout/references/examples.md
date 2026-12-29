# Worked examples

Each example shows the request, the confirmation summary to show the user, and the `create_workout` fields. Examples use sample paces and loads. Never reuse a number the user did not give you.

## 1. Steady run

Request: "Build me a 30 minute easy run."

Summary: **30 Minute Easy Run**, outdoor run. 30 min, no target.

- `workoutType` is `singleGoalWorkout`, `activityType` is `running`, `location` is `outdoor`, `swimmingLocation` is an empty string.
- `displayName` is "30 Minute Easy Run".
- `goal` has `type` `time`, `targetDuration` 1800 and `unit` `seconds`.

## 2. Timed intervals

Request: "40 minute interval run: 10 minute warmup, 5 x 3 minutes hard with 2 minutes easy, then a 5 minute cooldown."

Summary: **5 x 3 Minute Intervals**, outdoor run. Warmup 10 min, then 5 times (3 min hard, 2 min easy), cooldown 5 min.

- `workoutType` is `customWorkout`, `activityType` is `running`, `location` is `outdoor`, `swimmingLocation` is an empty string.
- `displayName` is "5 x 3 Minute Intervals".
- `warmup` has a `time` goal of 600 `seconds` and the `displayName` "Easy warmup".
- `blocks` holds one block with `iterations` 5 and two `steps`:
  - `purpose` `work`, a `time` goal of 180 `seconds`, `displayName` "Hard".
  - `purpose` `recovery`, a `time` goal of 120 `seconds`, `displayName` "Easy".
- `cooldown` has a `time` goal of 300 `seconds` and the `displayName` "Easy cooldown".

## 3. Distance repeats with a pace target

Request: "6 x 800 m at 5K pace with 2 minute jogs. My 5K pace is 4:30 per km."

Convert the pace: 4:30 per km is 270 seconds per km, so 3600 / 270 = 13.3 km/h. Use a narrow range around it and say so in the summary.

Summary: **6 x 800 m at 5K Pace**, outdoor run. Warmup 10 min, then 6 times (800 m at about 4:30 per km, 2 min jog), cooldown 10 min.

- `workoutType` is `customWorkout`, `activityType` is `running`, `location` is `outdoor`, `swimmingLocation` is an empty string.
- `displayName` is "6 x 800 m at 5K Pace".
- `warmup` has a `time` goal of 600 `seconds`.
- `blocks` holds one block with `iterations` 6 and two `steps`:
  - `purpose` `work`, `displayName` "800 m", a `goal` with `type` `distance`, `targetValue` 800 and `unit` `meters`, and an `alert` with `type` `speedRange`, `lowerBound` 13.0, `upperBound` 13.7 and `unitSpeed` `kilometersPerHour`.
  - `purpose` `recovery`, a `time` goal of 120 `seconds`, `displayName` "Jog".
- `cooldown` has a `time` goal of 600 `seconds`.

## 4. Gym straight sets

Request: "Barbell rows 3 x 10 at 40 kg, then overhead press 3 x 8 at 25 kg, 90 seconds rest."

Tell the user a set has no timer: they press next on the watch when it is done. Workouter names each step from its set, for example "10x Barbell row @ 40 kg".

Summary: **Back and Shoulders**, indoor strength. Barbell row 3 x 10 at 40 kg, overhead press 3 x 8 at 25 kg, 90 s rest between sets.

- `workoutType` is `customWorkout`, `activityType` is `traditionalStrengthTraining`, `location` is `indoor`, `swimmingLocation` is an empty string.
- `displayName` is "Back and Shoulders".
- `blocks` holds two blocks, each with `iterations` 3 and two `steps`.
- First block:
  - `purpose` `work`, a `goal` with `type` `open`, and a `strengthSet` with `exercise` "Barbell row", `reps` 10 and a `load` with `value` 40 and `unit` `kilograms`.
  - `purpose` `recovery`, a `time` goal of 90 `seconds`, `displayName` "Rest".
- Second block:
  - `purpose` `work`, a `goal` with `type` `open`, and a `strengthSet` with `exercise` "Overhead press", `reps` 8 and a `load` with `value` 25 and `unit` `kilograms`.
  - `purpose` `recovery`, a `time` goal of 90 `seconds`, `displayName` "Rest".

## 5. Pool swim with send-off times

Request: "Pool swim: 200 warmup, 4 x 100 freestyle on 1:45, 100 cooldown."

Summary: **Pool Send-Off Set**, pool swim. Warmup 200 m, then 4 times 100 m on 1:45, cooldown 100 m.

- `workoutType` is `customWorkout`, `activityType` is `swimming`, `location` is `indoor`, `swimmingLocation` is `pool`.
- `displayName` is "Pool Send-Off Set".
- `warmup` has a `goal` with `type` `distance`, `targetValue` 200 and `unit` `meters`.
- `blocks` holds one block with `iterations` 4 and one step: `purpose` `work`, `displayName` "Freestyle", and a `goal` with `type` `distanceAndDuration`, `targetDistance` 100, `distanceUnit` `meters` and `targetDuration` 105.
- `cooldown` has a `goal` with `type` `distance`, `targetValue` 100 and `unit` `meters`.

## 6. Open session

Request: "Just an open stretching session."

- `workoutType` is `singleGoalWorkout`, `activityType` is `yoga`, `location` is `indoor`, `swimmingLocation` is an empty string.
- `displayName` is "Stretching".
- `goal` has only `type` `open`.

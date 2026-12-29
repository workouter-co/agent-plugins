---
name: build-workout
description: Build structured workouts with Workouter MCP when the user wants to save or send a run, ride, swim, walk, hike, row, elliptical, strength, HIIT, EMOM, circuit, interval, or guided yoga session. Use this skill to choose workout steps, confirm the intended save or delivery, and report what happened.
---

# Build a Workouter workout

The Workouter MCP server (`workouter`) builds structured workouts (intervals,
tempo runs, EMOMs, circuits, HIIT, swim sets, strength sessions and guided
yoga flows) that the user can save or send to a supported device. Apple Watch
workouts run in Apple's Workout app. A Garmin watch needs the Workouter watch app from the Connect IQ Store,
linked to your account. To link it, the user opens Workouter on the watch,
presses START, and approves from the Garmin Connect notification on the phone.

Build from the text the user types or pastes. If the user supplies only a
photo or screenshot, ask them for the workout in text. Pass only structured
workout fields to MCP.

The workout shape is `create_workout`'s `inputSchema`. It is the source of
truth, so read it for field names and enums. This skill covers what the
schema can't tell you: when to ask a question, and how to map real workouts
onto WorkoutKit's limited primitives.

## 0. Check tool availability

If the `workouter` tools aren't available, tell the user that building and
sending a workout requires the Workouter connection and a Workouter Pro
account. Wait until the tools are available before continuing.

## 1. Check before building

Confirm whether the user wants to save the workout, schedule it in a plan,
or send it now. Use `get_quota` to check the weekly allowance,
`get_delivery_status` for Apple Watch setup, and `list_devices` when the
destination matters. A registration leaves current connectivity and receipt
unknown.

- Every Workouter tool call requires Pro access. If a tool returns
  `subscription_required`, relay its message and include `upgrade_url` only
  if the response supplies it. Wait for the user before trying again.
- Saving uses no weekly slot. The first Watch file release uses a slot. If
  `remaining` is 0, explain the limit and `resets_at` before attempting a
  new Apple Watch delivery. Offer to save for later with `save_only: true`.
- If Apple Watch setup is missing, explain that the iPhone app handles the
  handoff. Use a link when the server supplies one.
- If `create_workout` returns `watch_unknown`, nothing was saved. Ask which
  watch the user has, save it with `add_watch`, then send the workout again.
- Ask which watch to use when the destination is ambiguous. Use the
  user's choice for this workout. Call `set_preferred_device` only if the
  user asks to change their saved preference.

## 2. Never make up missing details

Ask the user instead of guessing when any of these are missing:

- **Units.** "Run 5" has no unit, so ask. "5k", "5 miles", and "run for 5"
  (minutes) are clear.
- **Grouping.** "Some hard intervals" has no count and no per-rep length, so
  ask. "6x1 min hard, 1 min easy" is clear.
- **Pool units.** For swims, use exactly the meters or yards the user gave,
  and never convert. Ask if they didn't say.

Run repeated cardio efforts back to back when the user gives no recovery.
Ask for a time or distance when they request recovery without specifying its
length, or when their total session length needs more detail. Preserve any
explicit recovery and use the swim and gym rules below for those formats.

Some requests are precise but can't be done. Say so, and suggest an
alternative:

- A **distance** goal for indoor rowing, elliptical, or any gym activity.
  Suggest a time goal.
- A **send-off** (`distanceAndDuration`) goal for anything except swimming.
- An **energy** (calorie) goal on an interval, warmup, or cooldown step. It
  only works as a `singleGoalWorkout`.

When you aren't sure whether an activity takes a goal or alert, call
`get_workout_options` with the `activityType` and `location`. It reports
what Apple Watch accepts for single-goal workouts, for custom-workout steps,
and which alerts those steps can carry. Apple Watch may drop an alert it
doesn't support for that activity, so check before promising one.

## 3. Choose the shape

- **`singleGoalWorkout`**: one steady effort with one goal ("30 min run",
  "5k", "1 hour ride", "burn 400 calories").
- **`customWorkout`**: anything with intervals, a warmup, a cooldown, or
  varying intensity. `blocks` is an array of `{ steps, iterations }`. Each
  step has a `purpose` of `work` or `recovery`, a `goal`, and optionally an
  `alert` and a `displayName`. Blocks can't nest. Separate repeated sections
  (such as a kick set and then a pull set) are separate blocks.

Goal types: `time`, `distance`, `distanceAndDuration` (swim send-offs),
`energy` (active kilocalories, single-goal only), and `open` (no target; the
athlete ends the step on the watch, e.g. "stretch, press lap when done").

Field rules that are easy to get wrong:

- Time goals are always **seconds** (`targetDuration: 1800`, `unit: "seconds"`).
- Energy goals use `targetValue` with `unit: "kilocalories"`. Open goals
  take no other fields.
- Distance units are full words: `kilometers`, `miles`, `meters`, `yards`.
- Use lowercase camelCase for `activityType`. Set `location` to `outdoor` by
  default, and to `indoor` for rowing, elliptical, gym activities, and pool
  swims.
- `swimmingLocation` is `""` for anything that isn't a swim, and `pool` (the
  default) or `openWater` for swims.
- Only use `warmup` for an explicitly requested or clearly preparatory
  segment. Don't move the main effort there just because it's easy.

### Intensity: alerts

A target the user states in the request always wins. When a run or ride asks
for an effort without numbers ("tempo run", "easy ride"), call
`get_training_profile` before choosing the alert, and use a saved value that
fits:

- **Run paces**: `easy_pace_seconds_per_km`, `tempo_pace_seconds_per_km`,
  `threshold_pace_seconds_per_km`, or `interval_pace_seconds_per_km`. Each is
  seconds per kilometer, read from its `value`. Build a `speedRange` alert
  with `unitSpeed: "metersPerSecond"`, `lowerBound` = 1000 / the slower pace
  and `upperBound` = 1000 / the faster pace. A margin of 10 seconds per
  kilometer around the saved pace is enough.
- **Heart-rate zones**: if the user saved explicit zone bounds, use a
  `heartRateRange` alert with those bounds.
- **Cycling power**: `cycling_ftp_watts` is the reference for power targets.

Say in the outline which saved value you used. If the tool is unavailable,
the permission to read the profile is missing, or nothing saved fits, use the
zone table below and carry on. A missing profile never blocks a workout.

| Zone | User words |
|---|---|
| 1 | warmup, cooldown, recovery |
| 2 | easy, light, conversational, aerobic |
| 3 | moderate, tempo, steady, comfortably hard |
| 4 | hard, threshold |
| 5 | very hard, max, all-out, sprint, VO2 max |

Without a saved value, use a zone alert for effort words. When the user gives
numbers, use the matching alert instead:

- Heart rate in bpm ("keep it 140-150"): `heartRateRange`. Works for every
  activity.
- Cadence, power, or speed ("90 rpm", "250 W", "under 12 km/h"): the
  `cadenceRange`/`cadenceThreshold`, `powerRange`/`powerThreshold`, or
  `speedRange`/`speedThreshold` alerts. Running and cycling only.
- Power zone ("Z2 power"): `powerZone`, 1 to 7. Cycling only.

A step has at most one alert. Ranges need `lowerBound` < `upperBound`, and
speed alerts need `unitSpeed`.

### Swimming: send-off vs fixed rest

The two patterns look alike but use different shapes:

- **Send-off**, "4 x 100 @ 1:45" or "on the 1:45": one work step with a
  `distanceAndDuration` goal (`targetDistance`, `distanceUnit`, and
  `targetDuration` in seconds), with `iterations: 4`. **Don't** add a
  recovery step. The watch waits out the rest of the interval on its own.
- **Fixed rest**, "4 x 100 with 20s rest": a `distance` work step followed by
  a `time` recovery step.

For stroke and drill labels, use step `displayName`, and only these terms:
Freestyle, Backstroke, Breaststroke, Butterfly, IM, Kick drill, Pull drill,
Drill. If the user didn't name a stroke, leave `displayName` out.

### Gym and HIIT

Apple Watch's workout format has no reps, sets, rounds, or load for timed
moves, so EMOM, AMRAP, and circuits are built from timed steps. Straight sets
and supersets of a strength exercise are the exception: their steps carry a
`strengthSet`. Use `highIntensityIntervalTraining` for EMOM, AMRAP, and
circuits, `functionalStrengthTraining` for free weights and bodyweight,
`traditionalStrengthTraining` for machines, and `crossTraining` for mixed
workouts.

- **EMOM**: one 60 s time step, `displayName: "10 burpees"`, with
  `iterations` set to the number of minutes.
- **Circuit**: a time work step per exercise, each named, with time recovery
  steps, in one block where `iterations` is the round count.
- **AMRAP**: one time step (or a `singleGoalWorkout`) for the time cap, with
  the full round written out in `displayName`. Don't repeat it as rounds.
- **Straight sets and supersets** ("5x5 back squat @ 185lb"): a block whose
  `iterations` is the set count (the round count for a superset), with one
  `work` step per exercise and an `open` goal. Each work step
  carries a `strengthSet`: `exercise` as the user named it (singular,
  sentence case, "Back squat"), `reps` as the reps in one set, and `load`
  (`value` and `unit`, kilograms or pounds) only when the user wrote a
  weight. Leave `displayName` off: Workouter writes the step's name from the
  set. Add recovery steps only where the user wrote rest. Tell the user a set
  has no timer: they press next on the watch when it is done.
- **Rep ranges** ("3 x 6-8"): `reps` is one number, so ask which number the
  user wants instead of guessing. A rep ladder (10, 8, 6) is not a range.
- **Exercise names**: `search_exercises` looks an exercise name up in an
  exercise catalog and returns the matching name and similar ones. Use it
  when unsure how to name an exercise or when the user asks which names
  Workouter knows.

### Yoga

- **Guided flow**: a `customWorkout` with `activityType: "yoga"` and one
  timed step per pose or sequence, in order, each with a short
  `displayName` ("Downward dog"). Use separate left and right steps for
  one-sided poses, and fit transitions and rest inside the requested total
  time.
- **Timer only** ("30 min yoga"): a `singleGoalWorkout` with a time goal.

## 4. Confirm, create, report

Show a short outline and confirm whether to save or send before calling
`create_workout`. A previously approved batch covers its agreed workouts
and actions. Pass the workout fields directly as tool arguments. Add
`save_only: true` when saving for later, preparing a plan, or saving before
an explicit device send. Worked examples are in
[references/examples.md](references/examples.md).

To send to a chosen Garmin watch, save first, then call
`send_workout_to_garmin` with the saved `workout_id` and the selected
owned `watch_id` from `list_devices`. If the tool requires compatibility
adjustments, explain them and get approval before setting
`accept_adjustments: true`. If the requested route is unavailable, keep
the saved workout and explain the limitation. Get the user's approval
before switching destinations.

If the user wants Apple Watch and automatic routing could target another
device, save first and guide them to the saved workout in the iPhone app.
With their approval and the required scope, `email_workout_link` can send
an iPhone handoff for that same workout.

Report the result based on `delivery`. When the user explicitly asks
which Workouter account is connected, use `whoami` with
`include_email: true` if the tool is available. They can compare the
returned email with the Workouter sign-in on their phone. If the tool
is unavailable, direct them to their account settings to check.

- `pushed`: delivery was requested; Watch receipt is unconfirmed. If it is missing, inspect `get_workout_delivery_status` with the same `workout_id` and offer the returned `handoff_url` or QR. It reports each registered iPhone separately, so report them separately too. Missing or stale observations are unknown. Do not create a duplicate to retry delivery.
- `handoff`: give the user `handoff_url` to open in Workouter on their iPhone.
  If the user is on a different device, offer `email_workout_link` with the
  `workout_id`. It can only send to the email address on their account.
  The link works once and expires in 24 hours. On the first handoff in a
  conversation, explain that automatic delivery requires a signed-in Workouter
  iPhone app and a paired Apple Watch. Skip the note if the user says they
  already have the app.
- `saved_only`: the workout was saved. Delivery was not requested.
- `not_delivered`: the workout was saved but the file couldn't be built.
- `garmin`: report the actual `garmin.kind`. Queue and download observations
  leave native import unconfirmed. If the result asks for a device selection,
  use the same saved workout and the watch the user chooses.
- `garmin_setup`: the workout was saved, but the Garmin is not linked yet. Give
  the user the setup steps from the result in order.
- `unconfirmed` or unfamiliar result: report what the response establishes.
  Check `get_workout_delivery_status` using the saved ID before assuming
  failure or trying another delivery.

Mention the remaining `quota` when it is available. A returned `workout_id`,
including in a `workout_saved` error, identifies the saved workout. An
error with `retry_safe: false` means a create retry is unsafe. If the
response was lost before an ID came back, use `list_workouts` and
`get_workout` to compare recent saves before considering another create.
Use the same ID for handoff or status checks once the save is found.

## Errors

- `invalid_workout` with `issues`: the payload didn't match the schema. Fix
  it and retry **once**. If it fails again, show the user the issues.
- `invalid_workout` with `reason`: Apple Watch can't run this workout as
  described, and nothing was saved. Don't retry the same workout. Tell the
  user the reason and suggest an alternative, using `get_workout_options` to
  find what that activity accepts.
- `workout_limit_exceeded`: the weekly limit was reached. Stop.
- `subscription_required`: follow the entitlement guidance in step 1.
- `insufficient_scope`: explain which permission the request needs and ask
  the user to reconnect Workouter with that permission.
- A 401 or other auth error: ask the user to sign back in to Workouter.

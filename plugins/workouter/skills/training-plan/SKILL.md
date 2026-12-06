---
name: training-plan
description: Build a multi-week training plan toward a goal, such as a 10k in 8 weeks, a first marathon, a cycling event or getting back into regular gym sessions, and schedule its workouts with Workouter. Use when the user asks for a plan, program or weekly schedule that spans more than one session.
---

# Training plan

Design the whole plan in the chat first. Save workouts to Workouter only after the user has agreed to the plan and to how many workouts to save.

## Steps

1. **Gather the basics,** in one short message, only what is missing: the goal and date (or number of weeks), current level (recent weekly volume or a recent race time), days per week, time per session, start date, timezone, and any injury or constraint. For injuries or health concerns, suggest checking with a professional, and keep the plan conservative.
2. **Design the plan in the chat.** Show a week-by-week table: sessions, purpose and rough length. Build load gradually, include easier weeks and a taper before an event, and keep rest days. Ask for changes before saving anything.
   If the user already has a plan (`list_plans`), read it with `get_plan` first and use its `notes` as background before changing or extending it.
3. **Check the limits before saving.**
   - Call `get_quota`. Saving a workout uses no quota. A workout uses one of the weekly slots when it is first sent to the watch, and a planned workout is sent ahead of its date, so a whole plan can be saved at once. If a week of the plan holds more sessions than the weekly `limit`, tell the user that some of that week's sessions won't reach the watch.
   - Call `list_devices`. If there are several devices and none is preferred, ask which one to use and save it with `set_preferred_device` before saving any workout, as the `build-workout` skill describes.
   - Check that `create_plan` is among your available tools.
4. **Agree what to save now.** With `create_plan` available, offer to save the whole plan, and say that each workout goes to the watch ahead of its date, not now. Without it, every saved workout is sent to the watch at once and uses a slot, so offer only the next sessions that fit the remaining quota. Get a clear yes.
5. **Create the workouts.** For each session, build and call `create_workout` as the `build-workout` skill describes, with `save_only: true` when `create_plan` is available so nothing is sent before its date, with its worked examples in [../build-workout/references/examples.md](../build-workout/references/examples.md). The agreed list counts as the confirmation, so don't ask again per workout. Keep each `workout_id` with its intended date.
6. **Schedule them if you can.**
   - If `create_plan` is available, call it once with the plan `name`, `start_date`, `timezone`, `days` (each a `date` in YYYY-MM-DD and a `workout_id`) and `notes`: a short summary of the goal, the user's level and their constraints, so a later conversation can pick the plan up. The user can see the notes. A `workout_id` can appear only once, so every day needs its own workout. Days can't be added to an existing plan. Confirm with `get_plan`. Each planned day is sent to the user's iPhone the day before its date by default, and the Workouter app schedules it for that day. A day that can't be sent, for example because no Apple device is registered, is marked skipped once its date has passed. So call `get_delivery_status` first, and warn the user if it reports `can_auto_push: false`.
   - If it isn't available, don't say the plan is scheduled in Workouter. Give the full schedule in the chat, and offer to save each following week's workouts when the user is ready.
7. **Changing a saved plan.** `update_plan_day` changes one day per call: `new_date` moves it, `workout_id` swaps in another saved workout that no other day uses, and `skip` (with an optional `reason`) skips it. A move reuses the saved workout and costs no quota. `remove_plan_day` removes an upcoming day; days already delivered, done or skipped stay as the plan's record.
   - If the day was already delivered and is dated today or later, moving it also removes the original from the Apple Watch. Ask the user to confirm that removal, then retry the same move with `confirm_watch_removal: true`. The iPhone removes the old entry when it next syncs.
   - If the tool says the original must be removed by hand, ask the user to remove it on the watch, and set `watch_workout_removed: true` only after they confirm it is gone.
   - When the plan's goal or constraints change, update its notes with `update_plan_notes`.
8. **Close with what happened:** which workouts were saved, which weeks remain unsaved, and how to continue. Report delivery and errors the way the `build-workout` skill does, including its one-time app note.

## Rules

- Never invent a workout, date or `workout_id`. Use only IDs returned by tools.
- Tell the user before saving if the quota won't cover the sessions being sent, rather than saving some and dropping the rest silently.
- Treat a goal like "a 10k in 8 weeks" as the user's, and be honest when it looks unrealistic for their level.

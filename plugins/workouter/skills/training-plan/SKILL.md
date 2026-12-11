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
   - Call `get_quota`. Handle authorization and entitlement errors as described in the `build-workout` skill before making writes. Saving workouts uses no quota, so the whole approved plan can be saved at once. A workout uses a weekly slot at its first Watch file release. Planned delivery starts the day before each workout by default, so check the user's quota window and existing transfers before estimating spare capacity.
   - Check whether `create_plan` is available. For automatic plan delivery, use `get_delivery_status` to check Apple Watch setup. Explain the setup gap if `can_auto_push` is false. Workouter's automatic plan schedule uses the iPhone and Apple Watch path.
4. **Agree what to save now.** Offer scheduled workouts when the plan tool is available. Otherwise offer the schedule in chat and to save the agreed workouts individually without sending them. Get a clear yes.
5. **Create the workouts.** For each agreed session, call `create_workout` with `save_only: true`. Use the [workout examples](../build-workout/references/examples.md) to build the arguments. Keep each returned `workout_id` with its date. If a save response is ambiguous, check recent workouts before creating another copy.
6. **Schedule them if you can.**
   - If `create_plan` is available, call it once with `name`, `start_date`, `timezone`, `days` (each a `date` in YYYY-MM-DD and a `workout_id`) and optional user-visible `notes` about the goal and constraints. Each date needs its own saved workout ID. The current tools can change or remove existing plan days. Confirm with `get_plan`. If the response is lost, check `list_plans` and inspect matching plans with `get_plan` before considering a retry.
   - If `create_plan` is unavailable, say which workouts were saved individually and give the schedule in chat. An individually saved workout has no plan schedule.
   - Report plan status separately from device receipt. A plan day marked `delivered` means the Apple push was accepted. Use `get_workout_delivery_status` with the workout ID for phone observations. A day whose delivery could not be requested stays upcoming until it is marked skipped after its date passes.
7. **Changing a saved plan.** `update_plan_day` changes one day per call: `new_date` moves it, `workout_id` swaps in another saved workout that no other day uses, and `skip` (with an optional `reason`) skips it. A move reuses the saved workout and costs no quota. `remove_plan_day` removes an upcoming day; days already delivered, done or skipped stay as the plan's record.
   - For a day marked `delivered` and dated today or later, ask the user to confirm removal of the original before retrying the move with `confirm_watch_removal: true`. The updated schedule requests removal on a compatible iPhone's next sync. Check the result before promising the old entry has been removed.
   - If the tool says the original must be removed by hand, ask the user to remove it on the watch, and set `watch_workout_removed: true` only after they confirm it is gone.
   - When the plan's goal or constraints change, update its notes with `update_plan_notes`.
8. **Close with what happened:** which workouts were saved, which weeks remain unsaved, and how to continue. Report delivery and errors the way the `build-workout` skill does, including its one-time app note.

## Rules

- Never invent a workout, date or `workout_id`. Use only IDs returned by tools.
- Tell the user which planned deliveries may fall outside the available allowance. A quota warning can coexist with saving all approved workouts.
- Treat a goal like "a 10k in 8 weeks" as the user's, and be honest when it looks unrealistic for their level.

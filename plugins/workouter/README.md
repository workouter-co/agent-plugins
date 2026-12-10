# Workouter plugin for Claude

Workouter turns any workout description into a structured workout, and any goal into a multi-week training plan, and sends them to your Apple Watch. Describe a session in plain English or paste your coach's notes, and Claude builds the warmup, intervals, recoveries and cooldown, with time or distance goals and heart-rate, pace or power targets where your watch supports them. This plugin adds two skills and three commands to Claude and connects it to the Workouter service.

The plugin and the Workouter connector share one set of tools.

## What it does

| Part | Use it when you want to |
| --- | --- |
| `build-workout` skill | Turn typed or spoken text, a coach's notes, or another assistant's plan into a workout. Claude asks only for what is missing, shows a short summary, then saves and sends it. |
| `training-plan` skill | Build a multi-week plan from a goal, such as a 10k in 8 weeks, and save its workouts to Workouter. |
| Create | Build a workout from a description and deliver it |
| List | List your recent workouts |
| Status | Check your plan, remaining weekly quota, and whether an Apple Watch is registered |

Worked examples live in `skills/build-workout/references/`.

## Requirements

- A Workouter Pro account. Eligible accounts get a one-month free Pro trial when they connect.
- The Workouter iPhone app, signed in, with an Apple Watch paired, for automatic delivery to the watch. Without a registered watch, Workouter gives you a link and QR code to open on your iPhone, and the iPhone app sends the workout over.
- Garmin delivery is coming soon.

## Supported surfaces

The plugin works in Claude chat, Cowork, and Claude Code. The three commands are available as skills in chat.

## Privacy and data

- The plugin connects only to Workouter's hosted service.
- When you ask for a workout, Claude sends that workout (activity, goals, targets, names) to your Workouter account.
- Sign-in uses OAuth with Workouter. The plugin stores no keys or tokens. Workouter asks for permission to read your account and workouts, and optionally to create workouts and to email a workout link to the address on your account.
- Workouter keeps the workouts you save in your account.

## Limits to know about

- Apple Watch doesn't count reps or sets. For straight sets and supersets, Workouter saves each set's exercise, reps and load and shows them in the step's name, with a 60-second placeholder timer that isn't a real set timer. A rep range such as 6-8 is checked with you rather than guessed.
- Delivery is requested, not confirmed. Workouter reports what it has observed and never claims a workout is on your watch.
- Saving a workout uses none of your weekly limit. A workout counts once, when it is first sent to your watch.
- Claude saves a training plan to Workouter when plan tools are available, and otherwise gives you the schedule in the chat. Planned days are sent to your iPhone the day before their date, so a day with no registered Apple device is skipped once its date passes. Claude keeps short plan notes (your goal and constraints) that you can see, so a later conversation can pick the plan up. A day already sent to your watch can still be moved once you confirm removing the original from the watch.

## License

MIT. See `LICENSE`.

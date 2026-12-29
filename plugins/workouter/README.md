# Workouter plugin for Claude

Build structured workouts and multi-week plans with Claude through Workouter. Describe a session in plain English or paste your coach's notes. Claude can build the warmup, intervals, recoveries and cooldown, with time or distance goals and heart-rate, pace or power targets where your watch supports them. This plugin adds two skills and three commands for saving workouts, requesting delivery and checking status.

The plugin and the Workouter connector share one set of tools.

## What it does

| Part | Use it when you want to |
| --- | --- |
| `build-workout` skill | Turn typed or spoken text, a coach's notes, or another assistant's plan into a workout. Claude asks only for what is missing, shows a short summary, then saves or requests delivery as agreed. |
| `training-plan` skill | Build a multi-week plan from a goal, such as a 10k in 8 weeks, and save its workouts to Workouter. |
| Create | Build and save a workout, or request delivery |
| List | List your recent workouts |
| Status | Check your plan, remaining weekly quota, and whether an Apple Watch is registered |

Worked examples live in `skills/build-workout/references/`.

## Requirements

- A Workouter account to connect. MCP tool calls require Pro access. Eligible accounts can start a free trial when Workouter offers it.
- The signed-in Workouter iPhone app with a paired Apple Watch for automatic delivery requests. Use the iPhone handoff link or QR code when supplied.
- A Garmin watch needs the Workouter watch app from the Connect IQ Store, linked to your account.

## Supported surfaces

The plugin works in Claude chat, Cowork, and Claude Code. The three commands are available as skills in chat.

## Privacy and data

- The plugin connects only to Workouter's hosted service.
- When you ask for a workout, Claude sends that workout (activity, goals, targets, names) to your Workouter account.
- Sign-in uses OAuth with Workouter. The plugin stores no keys or tokens. Workouter asks for permission to read your account and workouts, and optionally to create workouts and to email a workout link to the address on your account.
- Workouter keeps the workouts you save in your account.

## Limits to know about

- Apple Watch doesn't count reps or sets. For straight sets and supersets, Workouter saves each set's exercise, reps and load and shows them in the step's name, with a 60-second placeholder timer that isn't a real set timer. A rep range such as 6-8 is checked with you rather than guessed.
- Workouter reports observed delivery stages. A push request or iPhone scheduling leaves Watch receipt unknown. Use the saved workout to check delivery before creating another copy.
- Saving uses none of your weekly allowance. A workout counts once at its first Watch file release.
- Claude can save an agreed schedule using the plan tools. When scheduling is unavailable, Claude can save workouts individually and give you the schedule in chat. Planned Apple Watch delivery starts the day before each workout by default. An unsent day becomes skipped after its date passes. Moving a day that already requested delivery may require confirmation to remove the original.

## License

MIT. See `LICENSE`.

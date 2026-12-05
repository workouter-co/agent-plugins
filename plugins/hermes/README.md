# Workouter for Hermes

Build structured workouts and training plans with Hermes and send them to your
Apple Watch through [Workouter](https://workouter.co). Describe a session in
plain language, such as "6 x 800 m at 5K pace with 2 minutes easy between", or
paste your coach's notes, and Hermes builds the warmup, intervals, recoveries
and cooldown, with time or distance goals and heart-rate, pace or power alerts
where your watch supports them. It handles runs, rides, swims, HIIT, EMOMs,
circuits, Hyrox sessions and strength work, and can lay out a multi-week plan
whose workouts reach your watch on their days.

Workouts run in Apple's Workout app on the watch.
Garmin delivery is coming soon.

This package is configuration only: one remote MCP server entry. It ships no
code, no dependencies, no credentials and no background jobs.

## Requirements

- A Workouter account with Pro. You can connect before upgrading; the tools
  answer with an upgrade message until the account has Pro. See
  https://workouter.co for plans.
- The Workouter iPhone app, signed in, with an Apple Watch paired, for
  workouts to arrive on the watch automatically. Without one, Workouter
  returns a link and QR code to open on your iPhone instead.

## Install

```bash
hermes plugins install workouter
hermes plugins enable workouter
```

## Sign in

Hermes does not start OAuth for a package's remote server by itself yet, so
add the server once with OAuth:

```bash
hermes mcp add workouter --url https://workouter.co/api/mcp --auth oauth
```

Follow the authorization link, sign in to Workouter and approve access. Hermes
stores the connection and refreshes its tokens. Your `config.yaml` entry
supplies the sign-in; the package's request to ask before each tool call
still applies.

Start a new session or run `/reload-mcp`, then ask "What is my Workouter
allowance?" or "Build me a 30-minute easy run with 4 strides."

If authorization fails or expires, run `hermes mcp login workouter`. If tools
are missing, run `hermes mcp test workouter`.

## What it can do, and what to know first

- **Network:** every tool call goes to Workouter's hosted server at
  `https://workouter.co/api/mcp`, which receives the tool arguments (workout
  descriptions and settings) and returns data from your Workouter account.
- **Reads:** your saved workouts, training plans, weekly allowance,
  subscription tier, registered watches and delivery status.
- **Changes:** creating a workout saves it to your account, uses one workout
  from your weekly allowance and sends it to your registered Apple Watch.
  Other tools create and edit training plans, set your preferred watch and
  email a workout link to your account's own address.
- **Approvals:** the package marks the server `untrusted`, so Hermes asks
  before every tool call, and calls fail closed in unattended runs.
- **Credentials:** sign-in uses OAuth in your browser. Hermes stores and
  refreshes the token; this package never sees it.
- **Permissions:** you choose what to grant when you sign in. Leave the
  optional create and email permissions unticked for read-only access.
- **Tool list:** Workouter controls the server's tools, which can change
  without a new package version.

Full setup and troubleshooting: https://workouter.co/docs/mcp. Support:
https://workouter.co/contact. Privacy: https://workouter.co/privacy.

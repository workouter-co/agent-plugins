# Workouter for Hermes

Build structured workouts and training plans with Hermes and request Apple
Watch delivery through [Workouter](https://workouter.co). Describe a session in
plain language, such as "6 x 800 m at 5K pace with 2 minutes easy between", or
paste your coach's notes, and Hermes builds the warmup, intervals, recoveries
and cooldown, with time or distance goals and heart-rate, pace or power alerts
where your watch supports them. It handles runs, rides, swims, HIIT, EMOMs,
circuits, Hyrox sessions and strength work, and can lay out a multi-week plan
whose workouts are scheduled for their dates.

Workouts run in Apple's Workout app on the watch.
A Garmin watch needs the Workouter watch app from the Connect IQ Store, linked to your account.

This package is configuration only: one remote MCP server entry. It ships no
code, no dependencies, no credentials and no background jobs.

## Requirements

- A Workouter account to connect. MCP tool calls require Pro access.
  Eligible accounts can start a free trial when Workouter offers it.
- The Workouter iPhone app, signed in, with an Apple Watch paired, for
  workouts to reach the watch automatically. Without a registered watch, or
  if a push fails, Workouter returns a link and QR code to open on your
  iPhone, which also needs the Workouter app.

## Install

```bash
hermes plugins install workouter
hermes plugins enable workouter
```

## Sign in

Hermes does not start OAuth for a package's remote server by itself yet
([Hermes issue #87253](https://github.com/NousResearch/hermes-agent/issues/87253)).
Add the connection under `mcp_servers` in your active Hermes profile's
`config.yaml`, **with the approval policy included**, before signing in:

```yaml
mcp_servers:
  workouter:
    url: https://workouter.co/api/mcp
    auth: oauth
    trust: untrusted
```

If your profile already has an `mcp_servers` section, add the `workouter`
entry there rather than replacing the section. Keep `trust: untrusted`: on
current Hermes releases this entry replaces the package's server entry,
including its approval policy. Then sign in:

```bash
hermes mcp login workouter
```

Follow the authorization link, sign in to Workouter and approve access. Hermes
stores the connection and refreshes its tokens. If sign-in fails or is
cancelled, stop rather than copying tokens or removing the approval policy.

Start a new session or run `/reload-mcp`, then ask "What is my Workouter
allowance?" or "Build me a 30-minute easy run with 4 × 20-second strides."

If authorization fails or expires, run `hermes mcp login workouter`. If tools
are missing, run `hermes mcp test workouter`.

## What it can do, and what to know first

- **Network:** every tool call goes to Workouter's hosted server at
  `https://workouter.co/api/mcp`, which receives the tool arguments (workout
  descriptions and settings) and returns data from your Workouter account.
  The package itself ships no telemetry; Workouter's service logs each request
  (account, connected client and tool name) and records workout creation and
  link emails, as its privacy policy describes.
- **Reads:** your saved workouts, training plans, weekly allowance,
  subscription tier, registered watches and delivery status. When you
  ask which Workouter account is connected, the read-only `whoami` tool
  can return its email with `include_email: true`.
- **Changes:** save a workout for later or request delivery. Saving uses no
  weekly allowance. A workout counts at its first Watch file release.
  Workouter can report iPhone observations. Check the Watch for the workout
  itself. You can also schedule saved workouts in plans, set a preferred
  watch, or email a workout link to your account address.
- **Approvals:** with the server marked `untrusted`, write-capable tool calls
  need your approval. Hermes remembers the choice you make (once, for the
  session or always), and a call that needs fresh approval is blocked when
  nobody can answer, as in scheduled runs.
- **Credentials:** sign-in uses OAuth in your browser. Hermes stores and
  refreshes the token; this package never sees it.
- **Permissions:** you choose what to grant when you sign in. Uncheck the
  write permissions for workouts, email and training settings when offered
  for read-only tool access.
- **Tool list:** Workouter controls the server's tools, which can change
  without a new package version.

Full setup and troubleshooting: https://workouter.co/docs/mcp. Support:
https://workouter.co/contact. Privacy: https://workouter.co/privacy.

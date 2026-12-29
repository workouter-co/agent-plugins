# Workouter plugin for Claude Code

Build and save structured workouts and training plans with Claude through
[Workouter](https://workouter.co), then request delivery to your Apple Watch.
Build intervals, tempo runs, EMOMs, circuits, swim sets and strength sessions.

## Requirements

- A Workouter account to connect. MCP tool calls require **Pro** access.
  Eligible accounts can start a free trial when Workouter offers it.
- The [Workouter iOS app](https://apps.apple.com/app/id6827345520) with an
  Apple Watch paired for automatic delivery requests. Use the iPhone handoff
  link when Workouter supplies one. Check the Watch for the workout itself.
- A Garmin watch needs the Workouter watch app from the Connect IQ Store, linked to your account.

## Install

### Claude Code

```
/plugin marketplace add workouter-co/agent-plugins
/plugin install workouter@workouter
```

Then run `/mcp`, pick **workouter**, and sign in. A browser window opens for
Workouter's OAuth consent. There is no API key to copy.

### Claude chat and Cowork

In Customize > Plugins, add Workouter from the directory or upload a zip of
the `plugins/workouter` folder. In the plugin's Connectors tab, connect
Workouter and sign in. Allow workout creation to save and send workouts.
Permission to email a workout link to yourself is optional.

## OpenClaw

OpenClaw installs this plugin as a Claude bundle, and turns the skill and
the commands into OpenClaw skills. Sign-in is a separate step, because
`openclaw mcp login` only works with servers in OpenClaw's own config:

```
openclaw plugins install workouter --marketplace workouter-co/agent-plugins
openclaw mcp add workouter --url https://workouter.co/api/mcp --transport streamable-http --auth oauth
openclaw mcp login workouter
```

`login` opens Workouter's consent page and picks up the loopback callback
automatically. To see the inline workout card, turn on OpenClaw's MCP Apps
host bridge (`openclaw config set mcp.apps.enabled true --strict-json`), then
restart the gateway.

To install only the workout-building skill, without the plugin, use
[ClawHub](https://clawhub.ai/workouter-co/skills/workouter):

```
clawhub install workouter
```

## Hermes and Codex

Portable packages for other agents live beside the Claude Code plugin:

- [`plugins/hermes`](plugins/hermes) for Hermes Agent
- [`plugins/codex`](plugins/codex) for Codex

Both are configuration only and point at the same hosted MCP server.

## What you get

| | |
|---|---|
| `/workouter:create <description>` | Build and save a workout, or request delivery |
| `/workouter:list [limit]` | Your recent workouts |
| `/workouter:status` | Plan, remaining weekly quota, and whether an Apple Watch is registered |
| `build-workout` skill | Used automatically when you ask Claude for a workout. It asks when details are missing, handles swim send-offs vs fixed rest, and maps EMOM, AMRAP, and circuits onto WorkoutKit |
| `training-plan` skill | Builds a multi-week plan from a goal, such as a 10k in 8 weeks, and can schedule its saved workouts in Workouter |

Examples:

```
/workouter:create 10 min warmup, 6x800m hard with 400m easy jog, 10 min cooldown
/workouter:create 8 x 50 free on the 1:00, then 4 x 100 kick with 20s rest (yards)
build me a 12 minute EMOM: 10 burpees
```

## Development

```
scripts/validate.sh          # manifest, MCP wiring, skill and command checks
/plugin marketplace add ./   # install from a local checkout
```

## Support

For help or to report a problem, email support@workouter.co. The
[Workouter tool reference](https://workouter.co/docs/mcp) describes the available tools.

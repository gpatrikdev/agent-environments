# agent-environments

## What this is

The environment definitions for our [Docker Sandboxes](https://docs.docker.com/sandboxes/).
A sandbox is started from two `sbxenv.yaml` files that `sbx` merges:

- **an environment** (`base/`): what every agent shares, the pinned skill kits and the
  MCP servers;
- **an agent** (`agents/<name>/`): which agent runs, plus anything only that agent needs.

So the skill list is written once, and supporting another agent is one small file.

## What it's for

You start a coding agent in an isolated sandbox from one of these files, so every
person, and every run, gets the same agent with the same skills and tools. The skills
themselves come from [agent-tooling](https://github.com/gpatrikdev/agent-tooling) as
published, versioned kits.

## Why we need it

- **Repeatable setups:** without these files, every sandbox depends on whatever is
  registered or installed on that person's computer. A file pins everything, so it
  can be reviewed and shared.
- **Fixed per environment:** each environment lists exactly its skill kits (with the
  shared skills store turned off) and exactly its MCP servers. Declaring servers in the
  file keeps the sandbox in static MCP mode, so the agent can't attach other servers.
- **Kept apart from the skills:** skills change and get released on their own; this
  repo only picks versions. Environment files can also run commands on your computer,
  so they get their own, stricter review, and this repo must never be mounted into a
  sandbox.

## Layout

```
base/sbxenv.yaml            shared: skill kits, skills store off, MCP servers
agents/claude/sbxenv.yaml   agent: claude
```

| Environment | Skills | MCP |
|---|---|---|
| [`base`](base/sbxenv.yaml) | all 27 from [agent-tooling](https://github.com/gpatrikdev/agent-tooling) | none (dynamic mode) |

| Agent | Kit | Model access |
|---|---|---|
| [`claude`](agents/claude/sbxenv.yaml) | Docker's official Claude Code kit | `/login` inside Claude Code, or `sbx secret set anthropic` |

When files are merged, later single values override earlier ones, and `kits:` lists
are combined, so an agent file can add its own kits without repeating the skills.
MCP servers with the same name are replaced by the later file.

Skill kits are published from
[gpatrikdev/agent-tooling](https://github.com/gpatrikdev/agent-tooling) as
`docker.io/cicauxd/skill-<name>:<version>`. The versions here must exist on Docker Hub
before an environment can start.

## One-time setup

Install the [sbx CLI](https://docs.docker.com/sandboxes-cli/install/) (v0.48.0 or
later, which skill kits need), then once per computer:

```console
sbx login                                         # Docker sign-in, to pull the skill kits
sbx secret set github --command 'gh auth token'   # optional: git push and gh in sandboxes
```

The second line lets sandboxes use your GitHub CLI login: Docker runs `gh auth token`
on your computer when needed, so the token never enters the sandbox. It needs `gh`
signed in on your computer (`gh auth login`).

### Model access

Either way, the real credential stays on your computer: Docker's proxy adds it to the
agent's requests, and the sandbox only ever sees a placeholder.

| Agent | Subscription | API key |
|---|---|---|
| Claude Code | type `/login` inside Claude Code; the proxy runs the sign-in | `sbx secret set anthropic` |

Other agents differ (Codex, for example, signs in from your computer with
`sbx secret set -g openai --oauth`); check the agent's page in the
[Docker Sandboxes docs](https://docs.docker.com/ai/sandboxes/) when adding one.

## Start an environment

Run from your **project** folder and give `sbx` the environment, then the agent:

```console
cd ~/code/my-project
sbx env plan ~/agent-environments/base ~/agent-environments/agents/claude   # preview
sbx env run  ~/agent-environments/base ~/agent-environments/agents/claude --name base-claude-my-project
```

`base` on its own has no agent and isn't meant to be run by itself.

Keep this repo **outside** any folder you mount into a sandbox: environment files can
run commands on your host, so an agent must not be able to edit them.

## Check it

```console
sbx inspect base-claude-my-project                       # workspace, kits, MCP mode
sbx exec base-claude-my-project ls /home/agent/.claude/skills
```

Confirm the mounted workspace is your project folder, not this repo.

## Change an environment

A sandbox keeps the kits and settings it was created with. After editing an
`sbxenv.yaml` (for example bumping a skill version), recreate the sandbox:

```console
sbx rm base-claude-my-project
sbx env run ~/agent-environments/base ~/agent-environments/agents/claude --name base-claude-my-project
```

`sbx rm` deletes the sandbox's own filesystem. Files in your mounted project folder
stay on your machine.

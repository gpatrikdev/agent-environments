# agent-environments

## What this is

The environment definitions for our [Docker Sandboxes](https://docs.docker.com/sandboxes/).
Each folder is one environment: an `sbxenv.yaml` that pins the agent, its skill kits and
its MCP servers.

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

| Environment | Agent | Skills | MCP |
|---|---|---|---|
| [`base`](base/sbxenv.yaml) | Claude Code | all 27 from [agent-tooling](https://github.com/gpatrikdev/agent-tooling) | none (dynamic mode) |

Skill kits are published from
[gpatrikdev/agent-tooling](https://github.com/gpatrikdev/agent-tooling) as
`docker.io/cicauxd/skill-<name>:<version>`. The versions here must exist on Docker Hub
before an environment can start.

## One-time setup

Install the [sbx CLI](https://docs.docker.com/sandboxes-cli/install/), then run once per
computer:

```console
./setup.sh
```

The script checks that `sbx` is v0.48.0 or later, signs you in to Docker, sets up model
access for Claude Code (an Anthropic API key, or a Claude subscription with `/login`),
and can let sandboxes use your GitHub CLI login. Every step asks first, so it's safe to
run again.

## Start an environment

Run from your **project** folder and point `sbx` at the environment:

```console
cd ~/code/my-project
sbx env plan ~/agent-environments/base     # preview what will be created
sbx env run  ~/agent-environments/base --name base-my-project
```

Keep this repo **outside** any folder you mount into a sandbox: environment files can
run commands on your host, so an agent must not be able to edit them.

## Check it

```console
sbx inspect base-my-project                       # workspace, kits, MCP mode
sbx exec base-my-project ls /home/agent/.claude/skills
```

Confirm the mounted workspace is your project folder, not this repo.

## Change an environment

A sandbox keeps the kits and settings it was created with. After editing an
`sbxenv.yaml` (for example bumping a skill version), recreate the sandbox:

```console
sbx rm base-my-project
sbx env run ~/agent-environments/base --name base-my-project
```

`sbx rm` deletes the sandbox's own filesystem. Files in your mounted project folder
stay on your machine.

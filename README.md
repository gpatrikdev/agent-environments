# agent-environments

[Docker Sandboxes](https://docs.docker.com/sandboxes/) environment files. Each folder
is one environment: an `sbxenv.yaml` that pins the agent, its skill kits and its MCP
servers.

| Environment | Agent | Skills | MCP |
|---|---|---|---|
| [`base`](base/sbxenv.yaml) | Claude Code | all 27 from [agent-tooling](https://github.com/gpatrikdev/agent-tooling) | none (dynamic mode) |

Skill kits are published from
[gpatrikdev/agent-tooling](https://github.com/gpatrikdev/agent-tooling) as
`docker.io/cicauxd/skill-<name>:<version>`. The versions here must exist on Docker Hub
before an environment can start.

## One-time setup

```console
sbx login
sbx secret set anthropic        # or sign in with /login inside Claude Code
```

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

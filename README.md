# agent-environments

Docker Sandbox environments. Each sandbox combines `base` with one agent, plus any
extra environments you pass.

```mermaid
flowchart LR
    B["base<br/>skills, rules, MCP"] --> R{{"sbx env run"}}
    W["web<br/>browser kits"] --> R
    A["agents/claude"] --> R
    C["agents/codex"] -.-> R
    R --> S["sandbox"]

    classDef example fill:none,stroke:#999,stroke-dasharray:4 4,color:#999
    class C example
```

Dashed: an example of what can be added.

## Setup

```console
sbx login
sbx policy init balanced
```

## Run

From your project folder:

```console
sbx env run ~/agent-environments/base ~/agent-environments/agents/claude --name my-project --env-arg project="$PWD"
```

`project` is the folder mounted into the sandbox. Without it, nothing is mounted.

With browser tools, add `web`, then allow each site the agent should open (from a second
terminal):

```console
sbx env run ~/agent-environments/base ~/agent-environments/web ~/agent-environments/agents/claude --name my-project --env-arg project="$PWD"
sbx policy allow network --sandbox my-project example.com
```

## Update

1. Release a new set or kit in [agent-tooling](https://github.com/gpatrikdev/agent-tooling).
2. Put its tag and digest in `base/sbxenv.yaml` or `web/sbxenv.yaml`.
3. Recreate the sandbox: `sbx rm my-project`, then run it again.

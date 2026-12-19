# agent-environments

Docker Sandbox environments. Each sandbox combines `base` with one agent, plus any
extra environments you pass.

```mermaid
flowchart LR
    B["base<br/>skills, rules, MCP"] --> R{{"sbx env run"}}
    W["web<br/>kits, MCP"] -.-> R
    A["agents/claude"] --> R
    C["agents/codex"] -.-> R
    R --> S["sandbox"]

    classDef example fill:none,stroke:#999,stroke-dasharray:4 4,color:#999
    class W,C example
```

Dashed: examples of what can be added.

## Setup

```console
sbx login
sbx policy init balanced
```

## Run

From your project folder:

```console
sbx env run ~/agent-environments/base ~/agent-environments/agents/claude --name my-project
```

## Update skills

1. Release a new set in [agent-tooling](https://github.com/gpatrikdev/agent-tooling).
2. Put its tag and digest in `base/sbxenv.yaml`.
3. Recreate the sandbox: `sbx rm my-project`, then run it again.

# agents

The agent registry of Agent Plane (platform ADR 0007, decision AP-1). Agent Plane reads this repository; it does
not change it.

| Path | What it is |
| --- | --- |
| `pools.yaml` | The pools (Sand backends) where agents can run. |
| `agents/<id>.yaml` | One agent definition. The file name is the agent ID. Schema: `nquandt/agentplane` `src/registry/schema.ts`. |
| `agents/<id>/` | Files that a definition names, such as persona instructions. |
| `tools/agentplane.js` | A bundle of the `agentplane` CLI: `check` for CI, `agent new` for a new agent (`tools/VERSION` names the Agent Plane version it was built from). Build it again from `nquandt/agentplane` when the registry schema changes. |

## Add an agent

`bun tools/agentplane.js agent new <id> --description <text> --team <id> --sponsor <object ID> --invoke-group <group ID>`
writes `agents/<id>.yaml` and a persona, checks the registry, and prints the steps that need a person: the Entra agent
identity, Sand's identities and `agentHost.identities`, the model login, Switchboard, and the pull request. Run it
first with no `--entra-agent-id` (it writes nothing and prints how to make the identity), then with the client ID.
`--help` lists the options. The whole flow: platform `docs/agent-onboarding.md`.

## Change an agent

1. Open a pull request. The owners of the agent (`.github/CODEOWNERS`) review it.
2. CI runs `agentplane check`. A registry with an error is refused as a whole.
3. After the merge, `publish.yml` publishes the registry and restarts Agent Plane, which reads the registry at the
   start (see [Publish](#publish)). No Agent Plane release is needed.

## Rules

- A pool that one person owns never hosts agents.
- An elevation needs a grant and the approval of a sponsor.
- An agent-to-agent edge needs both sides: `mayCall` on the caller and `acceptsFrom` on the callee.

## Publish

A push to `main` runs `publish.yml`: it checks the definitions, uploads them to Agent Plane's POC file share
(`/data/registry` in Agent Plane's resource group) and restarts Agent Plane. An agent change needs no Agent Plane release.
The workflow runs on a GitHub-hosted runner in the environment `poc` (deployments from `main` only) and signs in with
OIDC as an Entra app (a federated credential for the environment `poc`) that can write only that share and restart
only that app. Its Azure identifiers are environment secrets of `poc`. A manual run (`workflow_dispatch`)
publishes `main` again.

### Another organization

Another organization runs its own Agent Plane and publishes its own registry; it does not change `publish.yml` (it
publishes to the POC). From its own copy of these definitions (its identities in `environments`), signed in with `az`
with the rights in [`scripts/publish.sh`](scripts/publish.sh): `AGENTPLANE_RG=<its Agent Plane resource group>
scripts/publish.sh`, or the same steps in its own workflow. The agent `footing` needs no change for it: the
deployment's Footing sends the rule-pack repository in each run's input (`rulePackRepo`, `rulePackRef`).

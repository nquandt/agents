# Changelog

The registry has no versions: a merge to `main` publishes it (README, "Publish").

## Unreleased

- `agent-sandbox` names the Orchestra project `platform` (`orchestra.projects`, Agent Plane 0.17.0), with the persona
  `engineer` as lead and worker. An owner of that project can now pick the agent in Orchestra 5.21.0 project settings.
- `tools/agentplane.js` is built again from Agent Plane v0.17.0, so `check` knows `orchestra.projects`.

- Docs: `tools/VERSION` names the Agent Plane version that `tools/agentplane.js` was built from, v0.10.1 (the bundle
  is the same as a build of v0.10.0 and of v0.10.1). It said v0.8.0. The bundle does not change.

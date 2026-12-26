---
name: scan-secrets
description: Review attached folders for hardcoded secrets and report production and test results separately.
user-invocable: true
disable-model-invocation: true
---

# Secrets review

Default to standard. For explicit [profiles](../scan/profiles.md) resolve scope first. For scans follow [sast-secrets](../../agents/sast-secrets.agent.md) under [workspace rules](../../copilot-instructions.md) with one [publication](../sast-report/SKILL.md).

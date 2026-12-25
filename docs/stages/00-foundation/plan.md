# Stage 00: technical plan (plan review)

Status: approved
Based on: `spec.md`

## 0. Working in parallel

`status.yaml` lives per feature or bug, in `specs/<issue-number>-name/status.yaml` (the folder is created by spec-kit, numbered with the GitHub issue number, see `docs/adr/0004-*`), not as one global file in the repository. Parallel work means a manual `git worktree add` per task, a separate `claude` session per worktree. Collisions between parallel work items touching the same migration, contract, or table are not something the gate detects; that stays the user's responsibility.

## 1. Change categories

A hard rule, baked into `/stage-init` and `/ai-sdlc:approve`, not to be changed without editing those files: `infrastructure`, `security`, `data`, `payments` can never have `mode: auto`. Other categories, such as `feature` or `chore`, are not a closed list; any project using this plugin can add its own, while the hard rule for those four stands regardless.

## 2. Structure of the `ai-sdlc-plugin` repository

```
ai-sdlc-plugin/
  .claude-plugin/
    marketplace.json
  plugins/
    ai-sdlc/
      .claude-plugin/
        plugin.json
      agents/
        devops.md            # subagent_type: devops-engineer
        architect.md         # subagent_type: architect-reviewer
        security-auditor.md  # subagent_type: security-auditor
        qa.md                # subagent_type: qa-expert
        database.md          # subagent_type: postgres-pro
        code-reviewer.md     # subagent_type: code-reviewer
        test-automator.md         # subagent_type: test-automator
        documentation-engineer.md # subagent_type: documentation-engineer
        typescript-pro.md         # subagent_type: typescript-pro
        react-specialist.md       # subagent_type: react-specialist
        nextjs-developer.md       # subagent_type: nextjs-developer
        node-specialist.md        # subagent_type: node-specialist
        cloud-architect.md        # subagent_type: cloud-architect
        azure-infra-engineer.md   # subagent_type: azure-infra-engineer
        terraform-engineer.md     # subagent_type: terraform-engineer
        kubernetes-specialist.md  # subagent_type: kubernetes-specialist
        network-engineer.md       # subagent_type: network-engineer
        security-engineer.md      # subagent_type: security-engineer
        sre-engineer.md           # subagent_type: sre-engineer
        docker-expert.md          # subagent_type: docker-expert
        platform-engineer.md      # subagent_type: platform-engineer
        production-debugger.md    # subagent_type: production-debugger
        incident-responder.md     # subagent_type: incident-responder
      commands/
        work.md          # /work <issue>, drives the whole flow, includes the delegation table
        stage-init.md     # /stage-init, creates status.yaml for a new specification
        approve.md  # /ai-sdlc:approve
        status.md          # /status
        handoff.md          # /handoff
      scripts/
        check-prerequisites.sh  # SessionStart, warns on missing git/gh/python3/uv/jq
        gate-work.sh            # UserPromptSubmit, hard-blocks /work on a failed prerequisite check
        gate-implementation.sh  # PreToolUse, blocks Edit/Write/MultiEdit outside a pending feature's spec folder
        resume-nudge.sh         # SessionStart, lists specs stuck at planned/implementing
  docs/
    stages/00-foundation/{spec.md, plan.md, tasks.md, acceptance.md, decisions.md}
    adr/0001-voltagent-subagents.md
    adr/0002-no-bmad-no-claude-flow.md
    adr/0003-speckit-cli-not-plugin.md
    adr/0004-numbering-and-task-granularity.md
    adr/0005-single-gate-before-implementation.md
    adr/0006-agents-beyond-the-bundle.md
    adr/0007-versioning-and-native-tooling.md
    adr/0008-prerequisite-enforcement.md
    adr/0009-gate-mode-decided-at-plan-time.md
    adr/0010-hook-enforced-plan-gate.md
    adr/0011-parallel-task-batches.md
    adr/0012-work-bootstraps-constitution.md
    adr/0013-work-stays-prose-not-workflow.md
    THIRD_PARTY_LICENSES.md
  README.md
  CLAUDE.md
```

Agents under `agents/` are copied, reviewed content from `VoltAgent/awesome-claude-code-subagents` (MIT, attribution required, see `docs/THIRD_PARTY_LICENSES.md`), not a link or a submodule.

Important: rules that must hold during real work in a consuming repository (the delegation table, gate logic) live inside `plugins/ai-sdlc/commands/*.md`, not in `README.md`, `AGENTS.md`, or `docs/` at the repository root, since those files are not part of the installed plugin and do not reach a session in another repository.

## 3. Structure of a consuming repository

```
<repo>/
  .claude/
    settings.json        # extraKnownMarketplaces and enabledPlugins pointing at ai-sdlc-plugin
  README.md               # project minimum plus a link to ai-sdlc-plugin, without duplicating its instructions
  .gitignore
```

`.claude/settings.json`:
```json
{
  "extraKnownMarketplaces": {
    "ai-sdlc-plugin": {
      "source": { "source": "github", "repo": "rootsher/ai-sdlc-plugin", "ref": "ai-sdlc--v0.5.0" }
    }
  },
  "enabledPlugins": {
    "ai-sdlc@ai-sdlc-plugin": true
  }
}
```
`ref` pins a tag explicitly, see `README.md`, "Versioning".

## 4. Implementation steps

Create the repository on GitHub (`rootsher/ai-sdlc-plugin`, private, not marked as a template repository since it is a plugin to install, not to clone; consuming repositories are private and marked as template repositories).

Build the structure from sections 2 and 3, initialize git, commit, push.

Review and paste in the content of the six VoltAgent roles, with license attribution.

Write the commands (`work.md`, `stage-init.md`, `approve.md`, `status.md`, `handoff.md`); each is a short instruction file for Claude Code, not code.

Write `README.md` with a clear description of who does what and when during work on a change, plus a diagram.

`specify init` in the consuming repository is a separate step, done at first real use.

Validation: `claude plugin marketplace add`/`claude plugin install` locally before pushing.

## 5. Plan review criteria

Directory structure (sections 2, 3): approved.

`.claude/settings.json` format: approved.

The README diagram matches the real flow: approved.

Agreement to create the repository on GitHub: approved.

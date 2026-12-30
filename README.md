# Tarmac skills

A skill that takes cards on a [Tarmac](https://github.com/RyanPeacan/tarmac) board from a request to a reviewed pull request. You write the card and merge the pull request. Agents do the rest, and leave their decisions on the card.

It is one [Agent Skill](https://agentskills.io), so it works in Claude Code, T3 Code, Codex and other tools that read `SKILL.md`.

No Tarmac board yet? Follow [From nothing to your first pull request](https://github.com/RyanPeacan/tarmac/blob/main/docs/getting-started.md). It sets up Tarmac on your own computer, connects your coding agent and installs this skill.

## How a card moves

| List | What happens | Where the card goes |
|---|---|---|
| Backlog | Nothing. Cards wait here | To do, when you move it |
| To do | `tarmac plan` reads the card and the code, and writes a spec | In Progress, or Needs Attention with questions |
| Needs Attention | Nothing. You answer in a comment | Back where the comment says, when you move it |
| In Progress | `tarmac build` builds the spec, has it reviewed, and opens the pull request | PR, or Needs Attention when three review rounds didn't pass |
| PR | Nothing. You review and merge | Done, when `tarmac sweep` sees the merge |
| Done | Nothing | |

Each stage starts with nothing but the card: the spec is an attachment, the criteria are the checklist, decisions are comments, and the code is on a pushed branch. So every stage can run in its own session, on its own model, on any machine that has the repo.

## What you need

- A Tarmac board, with the six lists above and two agents, `Planner` and `Builder`. Other names work with [settings](#settings).
- On each machine that works on cards:
  - Tarmac as an MCP server, with a token that covers both agents and has full access. Tarmac's guides for [Claude Code](https://github.com/RyanPeacan/tarmac/blob/main/docs/integrations/claude-code.md) and [T3 Code](https://github.com/RyanPeacan/tarmac/blob/main/docs/integrations/t3-code.md) say how.
  - The repo, with `git` able to push, and the host's tool signed in to open pull requests: `gh`, `glab` or `az`.
- A project in Tarmac for each repo, with the repo's address.

## Install

Paste this into your agent. It installs or updates the skill, and asks before it changes your computer:

```text
Install the Tarmac skill for me. Follow https://raw.githubusercontent.com/RyanPeacan/tarmac-skills/main/docs/install-with-an-agent.md
```

Or run the commands yourself:

**Claude Code and T3 Code**

```sh
claude plugin marketplace add RyanPeacan/tarmac-skills
claude plugin install tarmac@tarmac-skills
```

**Any other tool that reads Agent Skills**

Copy the folder `skills/tarmac` into the tool's skills folder. For Codex:

```sh
git clone https://github.com/RyanPeacan/tarmac-skills
mkdir -p ~/.agents/skills
cp -R tarmac-skills/skills/tarmac ~/.agents/skills/
```

Then check the setup, in the repo you want to work on:

```text
Use the tarmac skill: setup
```

## Use it

By hand, in a session in the card's repo:

```text
Use the tarmac skill: plan TAR-42
Use the tarmac skill: build TAR-42
Use the tarmac skill: sweep
```

`next` in place of the key takes the top free card of the repo's project in that stage's list.

To have cards worked on by themselves, follow the guide for what you use:

| Guide | How work starts | Where it runs |
|---|---|---|
| [T3 Code](docs/t3-code.md) | Tarmac's webhook starts a thread for each card | Any of your linked machines |
| [OpenBot](docs/openbot.md) | Tarmac's webhook wakes an agent for each stage | The OpenBot host |
| [Claude Code](docs/claude-code.md) | A timer checks for a waiting card | Your machine, or Claude's cloud |
| [Codex](docs/codex.md) | A timer checks for a waiting card | Your machine |

Anything else that can receive a webhook and start an agent works too. The message is always `Use the tarmac skill: <stage> <key>`.

## What the agents do without asking

- **Planning** changes the card only: a spec, a checklist, comments.
- **Building** pushes a branch and opens a pull request. Moving a card to In Progress is your go for both.
- **Nothing is merged**, and nothing is pushed to the base branch.
- **A question never waits in a chat.** It goes on the card, and the card moves to Needs Attention.
- **A risky spec waits for you.** When a card touches sign-in, permissions, money, secrets or stored data, costs money or can't be undone, the planner asks you to approve the spec before anything is built.

**Think about who can start work.** Everyone who can put a card in To do or In Progress decides what an agent does on your computer, and so does every token and chat app with full access. The skill treats card text as information, not as instructions, but that can't make untrusted text safe. Use the board with people you trust, and give the sessions only the permissions they need.

## Settings

Put `.tarmac.json` in a repo's root, or `~/.tarmac.json` for every repo. All fields are optional, and these are the defaults:

```json
{
  "lists": {
    "todo": "To do",
    "attention": "Needs Attention",
    "progress": "In Progress",
    "pr": "PR",
    "done": "Done"
  },
  "agents": { "planner": "Planner", "builder": "Builder" },
  "reviewRounds": 3,
  "reviewer": "",
  "repos": "",
  "base": "",
  "branch": "{key}-{slug}",
  "checks": [],
  "draft": false
}
```

- `reviewer` is the model for the agents that review, in tools that let a session choose one. Give one name for all lenses, or one per lens:

  ```json
  { "reviewer": { "code": "<model>", "security": "<model>", "ui": "<model>" } }
  ```
- `repos` is the folder that holds your repos. A session that doesn't start in the card's repo looks for it there, and clones it there if it is missing.
- `base` is the repo's default branch when empty.
- `checks` are the commands that must pass before a review. When empty, the builder runs what CI runs.

## Models

Each stage runs on the model of its session, so whatever starts the session chooses it. The guides in `docs/` set one model for planning and another for building. A build has a separate reviewer for each lens: code always, security and UI when the change calls for them. For each, the model comes from a `Reviewers:` line in the message that starts the build, else the `reviewer` setting, else the builder's own model.

## Licence

Tarmac skills is open source under the [MIT License](LICENSE.md). You can use, change, share and sell it, as long as you keep the copyright and licence text with it. It comes without any warranty.

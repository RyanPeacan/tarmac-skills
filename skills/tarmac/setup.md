# Setup

Check that this machine, this repo and the board are ready, and tell the
person what is missing. This is the one stage where you talk to a person, and
you change nothing on the board.

Check each line, and show the result as a table with what to do about each
problem:

| Check | How |
|---|---|
| Tarmac answers | `whoami` works |
| The token can change cards | `whoami` says so, and covers the agents in the settings (`Planner` and `Builder` by default) |
| The lists exist | `get_board` has the five lists in the settings, with exactly those names |
| The repo has a project | `list_projects` has one whose repo is this repo's remote |
| Branches can be pushed | `git remote -v` shows a remote, and `git ls-remote` works |
| Pull requests can be opened | The host's tool is signed in, such as `gh auth status` |
| The checks are known | CI's config names them, or `checks` is set |

Only an admin can make lists, agents and tokens, in Tarmac's website. When
they are missing, say exactly what to make:

- **Lists:** the to-do and in-progress lists need "Send a webhook when a card
  lands here" on, if cards should start work by themselves, and "Send again
  until an agent claims the card" set to 15 minutes. The done list needs
  "Cards here are finished".
- **Agents:** the planner and the builder.
- **A token** that covers both agents, with full access, added to this
  machine as Tarmac's MCP server.

If the lists have other names, or the repo needs other settings, offer to
write `.tarmac.json`, and show it first.

Finish with what to do next: try `tarmac plan <card>` by hand on a small card,
and see the guides in `docs/` of this skill's repo to start work when a card
lands.

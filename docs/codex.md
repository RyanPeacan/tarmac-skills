# Run it with Codex

Codex reads the same skill, so it can plan and build cards too. You start a stage by hand, or a timer on your machine starts one whenever a card is waiting.

This guide follows Codex's documentation. We haven't run it from start to finish yet.

Codex can't receive Tarmac's webhooks, so this guide uses a timer. To start work the moment a card lands, use [T3 Code](t3-code.md) or [OpenBot](openbot.md), which can both run Codex.

## Before you start

- A Tarmac board with the lists and the agents `Planner` and `Builder`, as the [README](../README.md#what-you-need) says.
- A token that covers both agents, with full access.
- The repo on this machine, with `git` able to push and `gh` signed in.
- A project in Tarmac whose repo is this repo's address.

## 1. Install the skill

Paste the prompt from the [README](../README.md#install) into Codex. It follows [these steps](install-with-an-agent.md), which also cover updating. Codex reads skills from `~/.agents/skills`. The README has the commands too, if you would rather run them yourself.

## 2. Connect Tarmac

Add this to `~/.codex/config.toml`:

```toml
[mcp_servers.tarmac]
url = "https://tarmac.example.com/mcp"
bearer_token_env_var = "TARMAC_TOKEN"
```

Codex reads the token from the environment. Keep it in a file that only you can read, and load that file in your shell's profile:

```sh
read -rs TARMAC_TOKEN
touch ~/.tarmac-env && chmod 600 ~/.tarmac-env
printf "export TARMAC_URL='%s'\nexport TARMAC_TOKEN='%s'\n" "https://tarmac.example.com" "$TARMAC_TOKEN" > ~/.tarmac-env
echo '. "$HOME/.tarmac-env"' >> ~/.zshrc
```

Then start Codex in the repo and check the setup. Codex finds a skill by its name, so call it with `$`:

```text
$tarmac setup
```

## 3. Work on a card by hand

In a Codex session in the card's repo:

```text
$tarmac plan TAR-42
$tarmac build TAR-42
```

Codex asks before it writes outside its sandbox, which includes `git commit` and `git push`. Approve those as they come.

`next` in place of the key takes the top free card of this repo's project. After you merge a pull request, `$tarmac sweep` moves its card to Done.

## 4. Let a timer start the work

Without a person, nobody can approve anything. Codex's sandbox keeps `.git` read-only and has no network, so a build can't commit or push inside it. The only documented way around both is to switch the sandbox off:

```sh
cd ~/code/app
codex exec --dangerously-bypass-approvals-and-sandbox '$tarmac build next'
```

Codex's documentation says to avoid this flag unless you are in a dedicated machine or container. Take that seriously: with the timer on, everyone who can put a card in To do or In Progress starts an agent that can do anything your user can. Use a machine, a container or a user account that holds nothing else.

Starting a run only to find that no card is waiting still costs money. `scripts/waiting.sh` in this repo asks Tarmac first, for free, and prints the key of the card that waits.

1. Clone this repo, which has the script:

   ```sh
   git clone https://github.com/RyanPeacan/tarmac-skills ~/tarmac-skills
   ```

2. Save this as `~/tarmac-run.sh`, and make it executable with `chmod +x ~/tarmac-run.sh`:

   ```sh
   #!/bin/sh
   # Usage: tarmac-run.sh <plan|build> <list> <project in Tarmac> <repo folder>
   . "$HOME/.tarmac-env"
   KEY=$("$HOME/tarmac-skills/scripts/waiting.sh" "$2" "$3") || exit 0
   cd "$4" && codex exec --dangerously-bypass-approvals-and-sandbox "\$tarmac $1 $KEY"
   ```

3. Add the timer with `crontab -e`, one pair of lines for each repo. Cron has a short `PATH`, so set it to include the folders of `codex`, `git` and `gh`:

   ```cron
   PATH=/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin
   */10 * * * *  $HOME/tarmac-run.sh plan  "To do"       "Example app" $HOME/code/app >> $HOME/tarmac.log 2>&1
   5-59/10 * * * * $HOME/tarmac-run.sh build "In Progress" "Example app" $HOME/code/app >> $HOME/tarmac.log 2>&1
   0 * * * *     . $HOME/.tarmac-env && cd $HOME/code/app && codex exec --dangerously-bypass-approvals-and-sandbox '$tarmac sweep' >> $HOME/tarmac.log 2>&1
   ```

Run `~/tarmac-run.sh` once in a terminal before you trust the timer.

A card that is being worked on is claimed, so the next tick doesn't take it again.

## Change the models

Set `model` in `~/.codex/config.toml`, or choose one for a single run. `codex exec --help` lists the flag. To plan and build on different models, give each line of the timer its own.

## Scheduled tasks in the Codex app

The Codex app has its own scheduled tasks, which can run a prompt such as `$tarmac plan next` on a new worktree. The app has to be open, and a task runs in the sandbox, so a build may not be able to commit or push there. We haven't tried it.

## ChatGPT

ChatGPT can read and change cards as you, with [Tarmac's connector](https://github.com/RyanPeacan/tarmac/blob/main/docs/integrations/chatgpt.md). It can't run these stages: only agents can claim cards, and a chat has no repo to build in.

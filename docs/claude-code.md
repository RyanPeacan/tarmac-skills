# Run it with Claude Code

Claude Code can plan and build cards with nothing else installed. You start a stage by hand, or a timer on your machine starts one whenever a card is waiting.

Claude Code can't receive Tarmac's webhooks, so this guide uses a timer. To start work the moment a card lands, use [T3 Code](t3-code.md) or [OpenBot](openbot.md).

## Before you start

- A Tarmac board with the lists and the agents `Planner` and `Builder`, as the [README](../README.md#what-you-need) says.
- A token that covers both agents, with full access.
- The repo on this machine, with `git` able to push and `gh` signed in.
- A project in Tarmac whose repo is this repo's address.

## 1. Install the skill

Paste the prompt from the [README](../README.md#install) into Claude Code. It follows [these steps](install-with-an-agent.md), which also cover updating. The README has the commands too, if you would rather run them yourself.

## 2. Connect Tarmac

The first command waits for you to paste the token, so it stays out of your shell history:

```sh
read -rs TARMAC_TOKEN
claude mcp add --transport http --scope user tarmac https://tarmac.example.com/mcp \
  --header "Authorization: Bearer $TARMAC_TOKEN"
```

Then check the setup, in a session in the repo:

```text
Use the tarmac skill: setup
```

## 3. Work on a card by hand

In a session in the card's repo:

```text
Use the tarmac skill: plan TAR-42
Use the tarmac skill: build TAR-42
```

`next` in place of the key takes the top free card of this repo's project. After you merge a pull request, `Use the tarmac skill: sweep` moves its card to Done.

## 4. Let a timer start the work

A run without a person looks like this. `--permission-mode auto` lets Claude Code decide what is safe to run, and `--model` sets the model for that stage:

```sh
cd ~/code/app
claude -p "Use the tarmac skill: build next" --permission-mode auto --model claude-opus-5-6
```

Starting a run only to find that no card is waiting still costs money. `scripts/waiting.sh` in this repo asks Tarmac first, for free, and prints the key of the card that waits.

1. Clone this repo, and keep Tarmac's address and token in a file that only you can read:

   ```sh
   git clone https://github.com/RyanPeacan/tarmac-skills ~/tarmac-skills
   touch ~/.tarmac-env && chmod 600 ~/.tarmac-env
   printf "export TARMAC_URL='%s'\nexport TARMAC_TOKEN='%s'\n" "https://tarmac.example.com" "$TARMAC_TOKEN" > ~/.tarmac-env
   ```

2. Save this as `~/tarmac-run.sh`, and make it executable with `chmod +x ~/tarmac-run.sh`:

   ```sh
   #!/bin/sh
   # Usage: tarmac-run.sh <plan|build> <list> <project in Tarmac> <repo folder> <model>
   . "$HOME/.tarmac-env"
   KEY=$("$HOME/tarmac-skills/scripts/waiting.sh" "$2" "$3") || exit 0
   cd "$4" && claude -p "Use the tarmac skill: $1 $KEY" --permission-mode auto --model "$5"
   ```

3. Add the timer with `crontab -e`, one pair of lines for each repo. Cron has a short `PATH`, so set it to include the folders of `claude`, `git` and `gh`:

   ```cron
   PATH=/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/Users/you/.local/bin
   */10 * * * *  $HOME/tarmac-run.sh plan  "To do"       "Example app" $HOME/code/app claude-sonnet-5-6 >> $HOME/tarmac.log 2>&1
   5-59/10 * * * * $HOME/tarmac-run.sh build "In Progress" "Example app" $HOME/code/app claude-opus-5-6   >> $HOME/tarmac.log 2>&1
   0 * * * *     cd $HOME/code/app && claude -p "Use the tarmac skill: sweep" --permission-mode auto >> $HOME/tarmac.log 2>&1
   ```

Run `~/tarmac-run.sh` once in a terminal before you trust the timer. If cron can't use your sign-in, Claude Code's page on [running without a person](https://code.claude.com/docs/en/headless) says how to give it one.

A card that is being worked on is claimed, so the next tick doesn't take it again. Two runs in one repo at the same time are safe: the second one works in its own git worktree.

**Think about who can start work.** With the timer on, everyone who can put a card in To do or In Progress starts an agent on this machine. `--permission-mode auto` limits what it runs, but it still pushes branches and opens pull requests.

## Change the models

Change `--model` in the timer's lines. Reviewers use the `reviewer` setting in `.tarmac.json`.

## In Claude's cloud

Claude Code can also run on a schedule in Anthropic's cloud, as a [routine](https://code.claude.com/docs/en/routines), with no machine of yours switched on. We haven't tried this yet. From the documentation, it needs these changes:

- **The skill** goes in the repo itself, as `.claude/skills/tarmac`, because a cloud session starts from a fresh clone.
- **Tarmac** is added as a custom connector in your Claude account, with the header `Authorization` and `Bearer ` and the token as its value.
- **The prompt** is `Use the tarmac skill: plan next`, and a second routine has `build next`. A routine runs once an hour at most.
- **Branches** must start with `claude/` there. Put `{ "branch": "claude/{key}-{slug}" }` in the repo's `.tarmac.json`.
- **Pull requests:** `gh pr create` doesn't work in the cloud. Add to the build routine's prompt: `Open the pull request with "gh api -X POST repos/<owner>/<repo>/pulls", because "gh pr create" is refused here.`

A routine can also be started over an API, but that needs a token in a header, which Tarmac's webhooks can't send. So a card that lands can't start a routine without a small service in between.

## The Claude apps

Claude on the web, on the desktop and on your phone can read and change cards as you, with [Tarmac's connector](https://github.com/RyanPeacan/tarmac/blob/main/docs/integrations/claude.md). They can't run these stages: only agents can claim cards, and the apps have no repo to build in.

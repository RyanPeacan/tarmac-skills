# Install the skill with an agent

This page is for you, the agent. Someone asked you to install or update the Tarmac skill on their computer. Follow the steps in order.

The skill is the folder [`skills/tarmac`](https://github.com/RyanPeacan/tarmac-skills/tree/main/skills/tarmac) in the repo `RyanPeacan/tarmac-skills`. It takes cards on a [Tarmac](https://github.com/RyanPeacan/tarmac) board from a request to a reviewed pull request.

## Rules for every step

- **Ask before you change the computer.** Before anything that reaches further than one repo, show the exact commands, say what they change, and wait for a yes. That covers plugins, folders in the home folder, MCP servers and shell profiles. A yes covers only the commands you showed. Your tool's own permission prompt doesn't replace it. If nobody can answer, stop and report the commands.
- **Never touch the token.** Tarmac's token is a secret. Don't ask for it in the chat, and don't read it or put it in a command. Don't run or open anything that can show it: `claude mcp get tarmac` (it prints the token), `env`, `printenv`, `export` or `set` without arguments, `~/.claude.json`, `~/.tarmac-env`, `~/.t3/userdata/settings.json`, or the file where another tool keeps its MCP servers. If you see the token anyway, don't repeat it. Tell the person to revoke it in Tarmac and make a new one.
- **Never overwrite a copy that is already there** before step 2 says that you can.
- Fill in what is in `<angle brackets>` yourself. Write full paths, because a variable you set may be gone in your next command. Keep the quotes around them, since a path can have spaces. `<timestamp>` has none, such as `20261229-164000`.
- The commands are for macOS and Linux. On Windows, use WSL, or do the same with the tools you have.

## 1. Find out which tool you run in

You usually know this from your own instructions. If you don't, ask.

| You run in | Install the skill as | For the whole computer | For one repo |
|---|---|---|---|
| Claude Code | A plugin | `--scope user` | `--scope project` |
| Codex | A folder | `~/.agents/skills/tarmac` | `.agents/skills/tarmac` |
| Another tool that reads Agent Skills | A folder | The skills folder its documentation names | Often `.agents/skills/tarmac`. Check its documentation |

**T3 Code** runs one of these tools for you. You are in it if you have tools from a server called `t3-code`. Find out which provider runs this thread, and use that tool's row: Claude gets the plugin, every other provider gets the folder. If the person uses several providers for cards, each needs the skill. So does each computer.

Install for the whole computer, unless the person wants the skill in one repo only. For the plugin, run every command in that repo then.

In the steps below, `<skill folder>` is the full path from this table, ending in `/tarmac`, and `<scope>` is `user` or `project`.

## 2. Look for a copy that is already installed

Look for both kinds, because one computer can have both:

```sh
claude plugin list --json
ls -ld ~/.agents/skills/tarmac ~/.claude/skills/tarmac .agents/skills/tarmac .claude/skills/tarmac "<skill folder>"
```

The first command only works where Claude Code is installed. Look for the ID `tarmac@tarmac-skills` in what it prints. An entry counts when its scope is `user`, or when its `projectPath` is this repo. Its `installPath` is the copy, and its `scope` is `<scope>` from here on.

Claude Code also reads the folders in `.claude/skills`. If the skill is there and not a plugin, treat it as a folder, and don't install the plugin next to it.

**If a folder is a symlink** (`ls -ld` shows `->`), don't replace it. It leads to a folder that someone keeps elsewhere. Say where it leads and ask what to do.

Get the published skill in a new temporary folder. `mktemp` prints its path, which is `<work>` from here on:

```sh
mktemp -d
git clone https://github.com/RyanPeacan/tarmac-skills "<work>/tarmac-skills"
```

**Nothing installed for your tool:** go to step 3. Leave copies for other tools alone, and mention them.

**A copy is installed:** find out whether someone changed it. A copy that differs from the newest version may only be old, so compare it with every published version. `<installed>` is the full path of the copy. For a folder, that is also `<skill folder>` from here on, even if step 1 named another place. `<part>` is `.` for the plugin and `skills/tarmac` for a folder:

```sh
cd "<work>/tarmac-skills" &&
for c in $(git rev-list HEAD); do
  git cat-file -e "${c}:skills/tarmac/SKILL.md" 2>/dev/null || continue
  mkdir -p "<work>/old/$c"
  git archive "$c" | tar -x -C "<work>/old/$c"
  n=$(diff -r -x .git -x .in_use -x .orphaned_at -x .DS_Store "<work>/old/$c/<part>" "<installed>" 2>&1 | wc -l)
  echo $n "$c"
done | sort -n | head -n 1
```

It prints the closest published version, with the number of lines that differ.

- **0 lines:** nobody changed the copy. If this also prints nothing, the skill is up to date, so go to step 4:

  ```sh
  diff -r -x .DS_Store "<work>/tarmac-skills/skills/tarmac" "<skill in the copy>"
  ```

  `<skill in the copy>` is `<installed>` for a folder, and `<installed>/skills/tarmac` for the plugin. If it does print something, the copy is only old: update it as below.
- **More than 0 lines, or an error:** the copy has local changes, or you can't rule them out. Change nothing yet. Show the difference, with the commit it printed:

  ```sh
  diff -r -x .git -x .in_use -x .orphaned_at -x .DS_Store "<work>/old/<commit>/<part>" "<installed>"
  ```

  Then ask whether to keep the copy as it is, or to replace it and keep a backup. To keep it, go to step 4.

**If it prints nothing at all,** the comparison failed. Treat that as an error too.

**If the plugin is disabled** (`"enabled": false`), ask whether to turn it on with `claude plugin enable tarmac@tarmac-skills --scope <scope>`.

### Update a plugin

Show these commands and wait for a yes. Leave out the first two when nobody changed the copy:

```sh
mkdir -p ~/tarmac-skill-backups
cp -R "<installed>" ~/tarmac-skill-backups/plugin-<timestamp>
claude plugin marketplace update tarmac-skills
claude plugin update tarmac@tarmac-skills --scope <scope>
```

When the version number is still the same, `update` leaves the copy as it was, with any local changes. To replace such a copy, show these too and wait for a yes. Make the backup first:

```sh
claude plugin uninstall tarmac@tarmac-skills --scope <scope>
claude plugin install tarmac@tarmac-skills --scope <scope>
```

Then go to step 4. Tell the person where the backup is, if you made one.

### Update a folder

Show these commands and wait for a yes. They move the old copy away first, because copying onto it would mix old and new files. The backup must stay outside every skills folder, or a tool may load it as a second skill:

```sh
mkdir -p ~/tarmac-skill-backups
mv "<skill folder>" ~/tarmac-skill-backups/folder-<timestamp>
cp -R "<work>/tarmac-skills/skills/tarmac" "<skill folder>"
```

Then go to step 4. Tell the person where the backup is.

## 3. Install it

Only do this when step 2 found no copy for your tool. Show the commands and wait for a yes.

**Claude Code, also in T3 Code**

```sh
claude plugin marketplace add RyanPeacan/tarmac-skills --scope <scope>
claude plugin install tarmac@tarmac-skills --scope <scope>
```

**Codex and other tools, also in T3 Code**

`<skills folder>` is `<skill folder>` without `/tarmac` at the end. `<skill folder>` itself must not exist yet:

```sh
mkdir -p "<skills folder>"
cp -R "<work>/tarmac-skills/skills/tarmac" "<skill folder>"
```

If a command fails, show the error and stop. Don't try another way to install without asking.

## 4. Check that it is installed

| Tool | Proof | When the skill shows up |
|---|---|---|
| Claude Code | `claude plugin list` shows `tarmac@tarmac-skills` as enabled, and `claude plugin details tarmac@tarmac-skills` lists the skill `tarmac`. The `diff` below prints nothing | In a new session, or after the person types `/reload-plugins` |
| Codex | `<skill folder>/SKILL.md` exists, and the `diff` below prints nothing | By itself. If `/skills` doesn't list it, restart Codex |
| Another tool | The same as for Codex | In a new session, unless its documentation says otherwise |
| T3 Code | The proof for the provider that runs the thread | In a new thread |

```sh
diff -r -x .DS_Store "<work>/tarmac-skills/skills/tarmac" "<skill folder>"
```

For the plugin, compare with `<installPath>/skills/tarmac` instead. Read `installPath` from `claude plugin list --json` again, because an update changes it. For a folder in `.claude/skills`, the `diff` alone is the proof.

A copy that the person chose to keep still differs here. That is fine.

The Codex steps follow its documentation. We haven't run them ourselves yet.

Then delete the temporary folder `<work>`, and nothing else.

## 5. Connect Tarmac

If you have Tarmac's tools, call `whoami`. If it answers, go to step 6.

If you don't have them, Tarmac may still be connected, but only for new sessions. Ask the person whether they added it before. In Claude Code, `claude mcp list` also says so, without showing the token.

If it isn't connected, tell the person what only they can do. You can't do it for them:

1. **In Tarmac,** make the lists `To do`, `Needs Attention`, `In Progress`, `PR` and `Done`.
2. Open **Agents** and add `Planner` and `Builder`.
3. Open **Tokens** and make a token that covers both agents, with **Full access**, for the projects the agents should work on. Tarmac shows it once.
4. **On this computer,** enter the token in the place below. Never in this chat.

Ask for the address of their Tarmac, which isn't a secret, and put it in place of `https://tarmac.example.com`. If it starts with `http://` and isn't on this computer, warn them that the token would travel unencrypted, and stop here. Then give them the part for their tool.

The person types the commands with the token in **their own terminal window**. Don't run those yourself, and don't let them run through this chat, such as with `!` in Claude Code. They must run them one at a time: `read` waits for the token, shows nothing, and ends with Enter.

**Claude Code:** the person runs these in their own terminal:

```sh
read -rs TARMAC_TOKEN
claude mcp add --transport http --scope user tarmac https://tarmac.example.com/mcp --header "Authorization: Bearer $TARMAC_TOKEN"
unset TARMAC_TOKEN
```

**T3 Code:** the person opens **Settings → Tools** and adds an MCP server with the name `tarmac`, the URL `https://tarmac.example.com/mcp`, and the header `Authorization`. Its value is the word `Bearer`, a space and the token, marked **Secret**.

**Codex:** the token goes in a file that only the person can read. They run these in their own terminal, with the profile of their own shell in the last line:

```sh
read -rs TARMAC_TOKEN
touch ~/.tarmac-env && chmod 600 ~/.tarmac-env
printf "export TARMAC_URL='%s'\nexport TARMAC_TOKEN='%s'\n" "https://tarmac.example.com" "$TARMAC_TOKEN" > ~/.tarmac-env
unset TARMAC_TOKEN
echo '. "$HOME/.tarmac-env"' >> ~/.zshrc
```

Then the person opens `~/.codex/config.toml` and adds this at the end, unless it has a `tarmac` server already. Don't open that file yourself, because it can hold other secrets:

```toml
[mcp_servers.tarmac]
url = "https://tarmac.example.com/mcp"
bearer_token_env_var = "TARMAC_TOKEN"
```

**Another tool:** the person adds an MCP server over HTTP in the tool's own settings, with the same URL and header as for T3 Code. Never put the token in a file in a repo.

A new connection only works in a new session. For Codex, that session must start from a new terminal window.

## 6. Run the setup check

The check needs a session that has both the skill and Tarmac's tools, in a repo the person wants to work on. If this session has both, run it now. If not, ask the person to start a new session or thread there, and to send:

```text
Use the tarmac skill: setup
```

In Codex, that is `$tarmac setup`.

It changes nothing on the board. It shows what is ready and what is missing.

Finish by telling the person what you installed and where, which version was there before, where a backup is, and what they still have to do.

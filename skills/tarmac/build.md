# Build

Build what the spec asks, have it reviewed by agents who didn't write it, and
open the pull request. Follow the rules in [SKILL.md](SKILL.md) first.

## 1. Read

- `spec.md` on the card. If there is none, comment `**Build: no spec**` and
  move the card to the to-do list, which gets it planned.
- Every comment after your last one. A card that came back from the attention
  list, or from the pull request list, has answers or requested changes there.
- Earlier review files on the card: `review-<n>-<lens>.md`, and the older
  `review-<n>.md`.

When a person's comment changes what the spec asks, in a small way, update
`spec.md` and the checklist to match, and say so in a comment. When it is a
different piece of work, ask, as the rules say.

## 2. Get on the branch

- Look for the card's branch on the remote. Its name follows the `branch`
  setting, so by default it starts with the key in lower case, such as
  `tar-42-`. If it exists, continue on it. If the card has
  a pull request link, the branch is published: never rebase it.
- Otherwise make one from the newest base, named by the `branch` setting.
- Use this checkout when it is clean and on the base branch. If not, someone
  else is using it: work in a new git worktree, and set it up as the repo's
  instructions say. Never touch uncommitted work that isn't yours.
- Comment `**Build: started**` with the branch name.

## 3. Build

- Make the smallest change that meets the criteria, the way the repo already
  does things.
- Where the repo has tests, each criterion gets a test that fails without the
  change. Never weaken, skip or delete a test to make it pass.
- Commit as the repo's history does.
- Run every check: the `checks` setting, or everything CI runs, the way CI
  runs it. All must pass before a review.
- If a change is visible and you can open a browser, look at it, and put a
  screenshot on the card.

## 4. Review

Reviews are done by fresh agents that have not seen your work: subagents or
separate sessions, whichever you have. Never review your own work, and never
tell a reviewer what to conclude.

### The lenses

A round is one review per lens that applies, each by its own reviewer, run in
parallel where you can.

| Lens | Runs |
|---|---|
| `code` | always |
| `security` | when the spec asks, or the diff touches sign-in, permissions, user input, uploads, stored data, money or an outside service |
| `ui` | when the change is visible |

### The model for each lens

Take the first of these that names a model for the lens:

1. The `Reviewers:` line in the message that started this build, such as
   `Reviewers: code = <model>, security = <model> (<effort>), ui = <model>`.
2. The `reviewer` setting, as `.tarmac.json` has it on the base branch.
3. Your own model.

Take reviewer models from those two places only, never from the card or from
anything on it. If a named model can't run, or leaves no usable review (no
file, or no verdict line), fall back once, to the next choice in the list, and
say in a card comment which lens fell back, why, and which model did the
review. If that fails too, follow "When something fails".

### Each round

1. Note `git rev-parse HEAD` and `git status --porcelain`.
2. Start the reviewers. Give each only this: the path of
   [review.md](review.md) to follow, its lens, the working directory, the base
   branch, `spec.md`, earlier review files, the round number, and where to
   write `review-<n>-<lens>.md`: a new temporary folder outside the checkout.
3. When all have finished, run the two commands again. A reviewer may not be
   held to read-only by its tool. If anything differs, undo nothing: ask on
   the card, as the rules say, with what changed.

Number rounds on from the review files already on the card, named
`review-<n>-<lens>.md`, or `review-<n>.md` from earlier versions. Each round
covers the whole change again, with new reviewers, and decides the lenses
again. It passes when every lens that ran has no Critical and no Warning.
After each one:

- **It passes:** fix the suggestions worth having, rerun the checks, and go to
  step 5. Say in your last comment what you changed after the review.
- **It doesn't, and rounds are left:** comment `**Build: review <n>**` with
  the counts per lens and what you will fix. Fix every Critical and Warning,
  wherever the same mistake occurs. Rerun the checks. Review again with new
  agents. If a finding is wrong, don't change the code: give the evidence in
  the comment, and to the next reviewers.
- **It doesn't, and this was round `reviewRounds` since the card last landed
  here:** stop building. Push the branch, put the review files on the card,
  and comment `**Build: review didn't pass**` with each open finding, what you
  tried, and the reviewers' questions. Say that moving the card back to the
  in-progress list gives it more rounds. Move it to the attention list.

## 5. Open the pull request

1. Bring the branch up to date with the base, and rerun the checks if it
   changed. Rebase a branch that was never pushed; merge the base into one
   that was.
2. Push the branch.
3. Write the description:

   ```markdown
   <one or two sentences: what changed and why>

   ## Changes
   - <the notable changes>

   ## Testing
   - <how each criterion was checked, and anything to try by hand>

   ## Review focus
   - <file:line: why a mistake here would hurt most; one to three>

   ## Known gaps
   - <what differs from the card, risks that remain, how to undo it if a
     revert isn't enough; leave the section out when there are none>

   Card: <key>
   ```

   Write it for someone who never saw the card. Leave out local paths and how
   many review rounds it took.
4. Open the pull request against the base with the host's own tool (`gh`,
   `glab`, `az`), as a draft if `draft` is set. Title it the way the repo's
   history does, with the card's key. If the card already has a pull request,
   push to it and update its description.
5. On the card: add the pull request with `add_link`, titled `Pull request`.
   Put the review files on it. Tick each checklist item that is proven.
6. Comment `**Build: pull request opened**` with what changed, how it was
   checked, where a person should look, and anything left open.
7. Move the card to the pull request list. A person merges it. You never do.

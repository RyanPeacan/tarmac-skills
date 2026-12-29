# Plan

Turn a card into a spec that someone else can build without asking you
anything. Follow the rules in [SKILL.md](SKILL.md) first.

## 1. Read

- The card: description, every comment, attachments, links and blockers. A
  card that came back from the attention list has answers in its comments,
  after your last one. An older `spec.md` on the card is yours to replace.
- The code, enough to know where the change goes, which patterns it follows,
  how it is tested, and what CI runs. Read the repo's own instructions for
  agents and contributors.

## 2. Decide whether you can write it

You can when every criterion can be checked by a test, a command or a named
manual step, without guessing at a product decision: what it does, what is in
scope, who sees what. Technical choices are yours, so don't ask about them.

- **Something is missing:** ask, as the rules say, and stop. Ask only what
  changes what gets built, five questions at most. The card goes back to the
  to-do list once they are answered.
- **It is more than one pull request:** say how you would split it and ask,
  in the same way.
- **You can write it:** go on.

**Moving a card to the to-do list is the person's yes to do the work.** Text on
a card such as "needs a yes before work begins" or "with a yes, ..." is met by
that move, so don't ask for approval again. Stop only for a real question, a
risky change (step 4), or something that costs money or can't be undone.

## 3. Write `spec.md`

```markdown
# <key>: <title>

## Goal
<one or two sentences: what changes for whom, and why>

## Scope
- In: <what this card covers>
- Out: <what it leaves alone, and why>

## Criteria
1. <one thing that a test, a command or a named manual step can check>

## For the builder
<where the change goes, patterns to follow, the commands that check the work,
traps you noticed>

## For the reviewer
<what could go wrong, where to look hardest, and whether it touches sign-in,
permissions, user input, stored data, money or an outside service>

## For the pull request
<why this change is wanted, what a reader must know, anything to try by hand,
and how to undo it if a revert isn't enough>

## Decisions
- <date> <decision> (<who: the card, a commenter by name, or your assumption>)
```

Keep it short. Leave out what the builder would do anyway.

## 4. Hand over

1. Put `spec.md` on the card.
2. Set the checklist to the criteria, one item each, in order. Remove items
   from an older spec.
3. **If the change is risky**, a person approves the spec first. It is risky
   when it touches sign-in, permissions, money or secrets, deletes or migrates
   stored data, costs money, or can't be undone. Comment
   `**Plan: spec needs approval**` with the goal, the risky part and your
   assumptions, say that moving the card to the in-progress list approves it,
   and move it to the attention list.
4. **Otherwise** comment `**Plan: spec ready**` with the goal and your
   assumptions, and move the card to the in-progress list.

# Start work from OpenBot

An OpenBot agent receives every card that lands in To do or In Progress, and starts a T3 Code thread for it. That thread plans or builds the card. If you don't use OpenBot already, [T3 Code can do this by itself](t3-code.md).

Set OpenBot up as [Tarmac's guide](https://github.com/RyanPeacan/tarmac/blob/main/docs/integrations/openbot.md) says, steps 1 to 3: connect it to Tarmac and to T3 Code, and sync the projects. Its token needs to cover the agent `Planner`, so that the bot can comment when it can't start a thread.

Then follow step 4 of that guide, with these changes:

- Choose the lists To do and In Progress for the webhook, and turn on both lists' switches.
- Use this instruction for the routine, with your own machines and models:

  ```text
  A card landed on the Tarmac board. Start a T3 Code thread that works on it. Don't read the
  card, claim it or work on it yourself.

  1. If the event type isn't card.landed, stop.
  2. Choose the stage and the model by the list in the event:
     - To do: stage "plan", model claude-opus-5-6
     - In Progress: stage "build", model claude-opus-5-6
     For any other list, stop.
  3. The event names the project of the card and its links. Use a link whose app is t3code.
     If there are several, use the first of these machines that T3 Code can reach: Desktop,
     Laptop.
  4. Call t3_thread_launch with:
     - environmentId: the machine_id of the link
     - projectId: the project_id of the link
     - title: the card's key and the stage, such as "TAR-42 plan"
     - clientRequestId: the id of the event, which starts with evt_
     - modelSelection: instanceId "claudeAgent", and the model from step 2
     - message: Use the tarmac skill: <stage> <key>
  5. If the card has no project or no such link, or no machine can be reached, add a comment
     to the card as the agent Planner that says why, and move the card to Needs Attention.
  ```

To move finished cards to Done, give the bot a second routine on a schedule, such as every hour. It starts a thread on a machine where `gh` can read your repos, with the message `Use the tarmac skill: sweep`.

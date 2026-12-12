# Liberty Solutions agent team

The AI "departments" of Liberty Solutions, defined as Claude Managed Agents.
Reports are written for Sri Lankan clients, with money in LKR.

## What is here

| Path | What it is |
| --- | --- |
| `agents/engagement-manager/` | Lead agent (Claude Opus 5.5). Plans each engagement and delegates to the 7 departments below. Also holds `environment.yaml`, shared by all agents. |
| `agents/market-research/` | Market size, competitors, customers (web search on) |
| `agents/financial-modelling/` | 3-scenario forecast, break-even, funding need (Opus 5.5) |
| `agents/risk-compliance/` | Scored risk register, licences to confirm (Opus 5.5, web on) |
| `agents/growth-scaling/` | 3-stage scaling roadmap |
| `agents/marketing-brand/` | Go-to-market plan (web on) |
| `agents/quality-reviewer/` | PASS or fix list for each output (Opus 5.5) |
| `agents/report-studio/` | Client report and slide outline |
| `agents/client-intake/` | Talks to new clients, writes the Idea Brief (run on its own) |
| `agents/client-success/` | Answers questions after delivery (run on its own) |
| `supabase/migrations/` | Client File database schema, already applied to the `liberty-solutions` Supabase project |

Each `agent.md` holds the agent's settings at the top and its system prompt below.
Departments without web access are deliberate: they work only from what the Engagement Manager gives them.
Dynamic workflows are off on the Engagement Manager to keep cost inside the $30/month cap.

## One-time setup (founder)

1. Create a Claude Console account at https://platform.claude.com, add a payment method, and set a monthly spend limit of $30 in the organization's limits settings.
2. Install the `ant` command-line tool (version 2.18.0 or later):
   - macOS: `brew install anthropics/tap/ant`
   - Other systems: see https://github.com/anthropics/anthropic-cli/releases
3. Sign in: `ant auth login` (opens your browser). Check with `ant auth status`.

## Create the agents

Run from this folder:

```sh
ant apply --dry-run -v agents/engagement-manager/agent.md agents/engagement-manager/environment.yaml agents/client-intake/agent.md agents/client-success/agent.md
ant apply agents/engagement-manager/agent.md agents/engagement-manager/environment.yaml agents/client-intake/agent.md agents/client-success/agent.md
```

The Engagement Manager file lists the 7 departments, so `ant apply` creates them too.
It writes `claude-lock.json` with the new agent IDs: commit that file.

## Run an engagement

1. Start a session with `client-intake` and paste the client's enquiry; save the Idea Brief.
2. Approve the scope and price yourself.
3. Start a session with `engagement-manager` and the shared environment, paste the Idea Brief and approved scope, and let it run.
4. Read the final report; sign it off before sending it to the client.

Sessions can be started and watched from the Claude Console.
Set a budget on each session so one engagement can never use the whole month's cap.

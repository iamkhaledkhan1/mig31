# AGENTS.md

This is a Kirak project. The Kirak runtime serves a REST API from the JSON
files below; there is no generated code. Kirak's CLI reports the facts about
this project and the installed Kirak version: ask it instead of guessing.

## Running kirak

Use the `kirak` of this project's virtual environment, so the facts match the
Kirak version the project runs on: `.venv/bin/kirak` (Windows:
`.venv\Scripts\kirak.exe`). Without a `.venv`: `python -m venv .venv`, then
`.venv/bin/pip install -e .`. Commands work from any directory in the project.

## Files

- `kirak.json` -- modules, database (no password), providers. Per-environment
  values go in `kirak.local.json` (not committed).
- `models/<name>.json` -- one model per file, named by the file. Kirak adds
  `id`, `created_at`, `updated_at`, `deleted_at`; do not declare them.
- `agents/<name>.json` -- AI agents (the `ai` module).
- `mcp/<name>.json` -- MCP servers giving AI agents tools (the `mcp` module).
- `src/` -- all Python (hooks, tools, routes, tasks, providers), imported as `src.x`; `main.py` runs `src.register`.
- `migrations/` -- generated SQL. Never edit an applied migration. A git conflict in its `models_snapshot.json`: `kirak db makemigrations --merge`.
- `.env` -- secrets only, never committed. Never write a secret in kirak.json.
- `.kirak/` -- JSON Schemas of the installed Kirak (`kirak schema` rewrites them).

## Facts (add --json for one JSON document)

    kirak info                          project summary
    kirak modules [NAME]                modules, or one module in full
    kirak providers MODULE [TYPE]       providers: settings, secrets, extras
    kirak env                           env variables needed, set or not (names only)
    kirak schema --print model          schema of a model file (models, manifest, agent)
    kirak db status                     migrations applied / pending
    kirak db makemigrations --dry-run   SQL the next migration would contain

JSON output: `{"kirak_version", "command", "ok", "data", "problems", "update_available"}`; exit code
0 ok, 1 problems (each has a stable `code`), 2 usage error.

The running app describes the API it serves: `GET /docs` (Markdown for agents,
e.g. `curl http://localhost:8000/docs`) and `GET /openapi.json`.

## Kirak first

- Config, models with an explicit `access` block, modules and providers, then
  hooks -- Python last. Check `kirak providers MODULE` before integration code.
- Data only through the kirak facade and `kirak.graphql()`, no own database
  connection or raw SQL. Jobs run as guest unless the task sets `run_as`; never
  fix a permission error with `as_system()`. Never change the installed Kirak.

## After every edit

1. `kirak validate --strict --code --json` and fix every error. Check a draft
   model before writing it: `kirak validate models --file <model>.json --json`.
2. After a model change: `kirak db makemigrations --dry-run --json`; name each
   `data.drops` entry to the user (`--allow-data-loss` only after a clear yes);
   then `kirak db makemigrations <name>`, `kirak db migrate` (ask if not local).
3. New secrets: add the names `kirak env` lists to `.env`; never print values.

## Deploy (`kirak deploy --json --no-input`): only when asked, never retry a refusal as is

- Do not block: `kirak login --no-wait --json`, show the user `verification_uri` and `user_code`, then `kirak login --wait --json` until `authenticated`. `kirak deploy --no-wait --json` returns `job_id`: run `kirak logs --deploy ID --json` until the state is final. A problem's `next` is the command to run.
- `data.needs` (INSTANCE_REQUIRED, DATA_LOSS_BLOCKED, STUDIO_AHEAD): show the user its `question` and `choices`, never choose yourself; run the chosen one's `run_first`, then rerun with its `flags`. DATA_LOSS_BLOCKED: name each drop; `--allow-data-loss` only after a clear yes. `DRAFT_WAITING`: uploaded, but it waits for the user in Kirak Studio. Give them `data.draft_url`; Studio deploys it once they finish. Do not retry or choose a type yourself.
- Unclaimed (`restricted`, with `python_files`): give the user `claim_url`. Tell them `kirak deploy claim-code` prints their claim code. Do not redeploy: custom Python answers 403 INSTANCE_NOT_CLAIMED until the claim. Wait for the user.
- `STUDIO_AHEAD` / `DEPLOY_AHEAD`: `git pull` (a Studio PR named is merged by the user first), redeploy; `--discard-studio-changes` only when the user says so. If Studio does not know the live version's commit, ask for it to be committed and deployed again first. `MISSING_KEYS` warning: relay the key names verbatim (Studio or `kirak env push`).

## Project doc

`KIRAK.md` is the persistent project document. Read it before starting any
work. Update it as you go -- Overview (what the app does and who uses it),
Roles (keep in sync with model `access` blocks), Models (purpose of each),
Modules (enabled Kirak modules), Design Notes (every significant decision with
why it was made and any trade-offs). Overwrite the full file on each update;
never append fragments.

## Spec (.kirak/spec.json)

`.kirak/spec.json` is the machine-readable project spec -- keep it in sync with
`KIRAK.md` whenever roles, entities, or modules change:

    app            {name, description, phase}
    roles          [{id, name, description}]
    entities       [{id, name, table, owner_role, visibility, key_fields}]
    modules        [enabled module names]
    confirmed_assumptions  [scope decisions that are in-scope]
    not_building   [features explicitly excluded from scope]

Do not write the "progress" key -- that is owned by Kirak Studio.

Plugins for coding agents: https://github.com/kirak-io/kirak-agent-kit

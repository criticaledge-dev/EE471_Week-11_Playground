This is a major (breaking change) update
# EE471_Week-11_Playground
Week-11

## Windows PowerShell setup

Run these commands from the repository root with Python 3.13 installed.

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe manage.py migrate
.\.venv\Scripts\python.exe manage.py runserver
```

Open http://127.0.0.1:8000/polls/ to view the polls. A fresh SQLite database starts with an empty list.

## Release versioning

**CI Semantic Versioning** analyzes Conventional Commits on `main` since the highest reachable stable `vX.Y.Z` tag. It publishes one Git tag for a `fix:` (patch), `feat:` (minor), or `BREAKING CHANGE:` footer (major). Git tags are the release record. `VERSION` and `CHANGELOG.md` remain historical files and are no longer updated automatically.

The workflow reuses the existing `GH_TOKEN` secret for tag publication. Its release command uses the pinned semantic-release commit analyzer directly. The semantic-release 24.2.9 CLI probes `HEAD:main` with a dry-run push and also publishes Git notes. The project's release command sends only the new tag ref, so it needs permission to create tags without a bypass for protected `main`. A successful **CI Semantic Versioning** run continues to trigger **CD Localhost**.

## Manual PR review

Once **Human Review** is available on the default branch, open it in Actions, choose the same-repository PR head branch, and enter the full SHA you reviewed. After verifying the repository owner, triggering actor, and SHA, the `record-human-review` job publishes a `human-review` commit status with state `success` on that SHA. The workflow uses its built-in GitHub token with `statuses: write` for this request. A new PR head needs another review.

For the ruleset, require the `human-review` commit status alongside `lint`. The `record-human-review` job reports whether the workflow completed. On a trial PR, verify that the merge box shows the `human-review` status as satisfied for the exact head SHA. Also verify that a mismatched SHA or a non-owner dispatch publishes no success status, and that a new PR head needs its own status. After a Conventional Commit reaches protected `main`, verify the tag points to the expected commit and **CD Localhost** follows a successful release workflow.

Workflow dispatch evaluates the workflow definition from the selected ref. Treat the manual check as trustworthy only when workflow changes are themselves protected or reviewed through a trusted GitHub rule.

## Local Python linting

From the repository root, install the tools in the project environment and enable the Git hook:

```powershell
.\.venv\Scripts\python.exe -m pip install ruff==0.14.10 pre-commit==4.3.0
.\.venv\Scripts\pre-commit.exe install
.\.venv\Scripts\pre-commit.exe run --all-files
```

The format hook can edit Python files. Review those edits and rerun the checks. To check formatting without writing files, run `.\.venv\Scripts\ruff.exe format --check .`.

## Deploy to Windows localhost

Use a dedicated Windows runner with the `ee471-localhost` label. The runner account needs Python 3.13 available via `py -3.13`, Git, PowerShell, `tar.exe`, and `curl.exe`. Give it access to its own LocalAppData and keep TCP port 8000 available.

After a successful **CI Semantic Versioning** run from a push to `main`, **CD Localhost** checks out the latest `main` and runs the following command:

```powershell
.\deploy\deploy-localhost.ps1
curl.exe -i http://127.0.0.1:8000/polls/
```

Run those commands manually from a trusted checkout to test without Actions. For an isolated test, pass `-DeployRoot "$env:TEMP\ee471-deploy-test" -Port 18000` and use port 18000 in the URL. The script copies the committed Django files from the current checkout. The default deployment directory is `%LOCALAPPDATA%\EE471_Week-11_Playground` under the runner account. It contains the persistent SQLite database, virtual environment, PID records and per-deployment logs.

For the demo, open the successful **CD Localhost** run in Actions, then visit `http://127.0.0.1:8000/polls/` on the runner host. Redeploy and check that saved polls remain available.

<!-- Task 4 guardrail smoke test v2 -->
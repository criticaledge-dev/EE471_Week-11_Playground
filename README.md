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

On pushes to `main`, **CI Semantic Versioning** analyzes commits since the last release tag. Use Conventional Commits in the history that reaches main (including squash commit messages). A `fix:` increments patch, a `feat:` increments minor, and a footer such as `BREAKING CHANGE: remove the legacy endpoint` after a blank line increments major. The release commit updates `VERSION` and `CHANGELOG.md` and includes `[skip ci]`.

Configure the Actions repository secret `GH_TOKEN` with permission to push commits and tags to this repository. Commit the setup with a `chore:` message. Before the first demo PR, tag that exact setup commit `v1.0.0` and push main and the tag together with `git push --atomic origin main refs/tags/v1.0.0`. The tag establishes the starting version for semantic-release.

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

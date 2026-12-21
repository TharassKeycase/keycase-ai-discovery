# Keycase AI discovery agent

Let AI write your test keywords. Point Keycase at your web app. An agent on your computer opens
the app in a browser and explores it. You choose the keywords you want (such as "Log In",
"Add Customer" or "Verify Order"), and the agent writes and checks the Python code for them.
Keywords that work are added to your Keycase project, ready to use in flows.

```
Keycase (web)                          this agent (your computer)
─────────────                          ──────────────────────────
✨ Discover with AI  ───────────────►  opens your app, explores it
review proposed keywords  ◄─────────   proposes keywords
tick the ones you want, Write ──────►  writes the code, runs it, fixes it
keywords appear in the project ◄────   adds the keywords that work
```

The AI runs on the Keycase server, so you don't need an AI account or key. The browser, and
the code it writes, stay on your computer.

## What you need

- A Keycase account with **Discover with AI**, and a project to put the keywords in.
- **Python 3.10 or newer.** The installer tells you how to get it if it's missing.
- About 500 MB of disk space for the browser.
- A web app you **own or have permission to test**, preferably a test environment.

## Install

**1. Download this folder.** Either:

```bash
git clone https://github.com/TharassKeycase/keycase-ai-discovery.git
cd keycase-ai-discovery
```

or download the ZIP from GitHub (Code → Download ZIP) and unpack it.

**2. Run the installer.** It creates a private Python environment in `.venv`, installs the
Keycase SDK and the Chromium browser, and creates your settings file `.env`. It changes nothing
else on your computer.

| macOS / Linux | Windows |
|---|---|
| `./install.sh` | double-click `install.cmd`, or run `install.cmd` in a terminal |

**3. Create an agent token in Keycase.** The token lets this agent sign in to your Keycase
organization. You need to be an admin; if you aren't, ask your admin for a token.

1. Sign in to Keycase and click **AGENTS** in the left menu.
2. Open the **Agent Tokens** tab and press **Generate Token**.
3. **Token Name:** something you'll recognize later, such as `AI discovery on my laptop`.
4. **For which projects?**
   - **Selected projects:** tick the projects you want keywords for. The agent can only work
     in these projects. This is the safest choice.
   - **All projects:** the agent can work in every project of your organization.
5. Press **Generate Token**.
6. **Copy the token right away.** It starts with `agt_` and is shown only once. If you lose
   it, generate a new one and revoke the old one in the same list.

**4. Fill in your settings.** Open the file `.env` in this folder with any text editor. On
Windows: `notepad .env`. On a Mac, files starting with a dot are hidden in Finder, so open it
from your editor or with `open -e .env`. Then fill it in:

```ini
HTTP_URL=https://keycase.example.com/api   # your Keycase address, ending in /api
AGENT_TOKEN=agt_...                        # the token you just copied
AGENT_NAME=ai-discovery                    # how this agent shows up in Keycase
HEADLESS=false                             # false: watch the browser explore
```

For `HTTP_URL`, take the address you see in your browser when you use Keycase, keep only the
start, and add `/api`. For example, `https://acme.keycase.app/projects/12` becomes
`https://acme.keycase.app/api`.

Keep the token to yourself, like a password. `.env` stays on your computer and is never
uploaded to GitHub (it is listed in `.gitignore`). To stop a token from working, revoke it
under **AGENTS → Agent Tokens**.

**5. Start the agent.**

| macOS / Linux | Windows |
|---|---|
| `./start.sh` | double-click `start.cmd` |

It prints `Waiting for a discovery from Keycase`. Leave it running, and stop it with Ctrl+C.

## Your app's login

If your app has a login, the agent needs a user to sign in with. You store that user in a
Keycase **environment**, a named set of variables in your project, and pick the environment
when you start a discovery. Skip this section if you only want to explore public pages.

1. Open your project and click **ENVIRONMENTS** in the left menu.
2. **Create an environment.** Type a name in **Environment Name**, for example
   `Test - MyApp`, and press **Add** or Enter.
3. Select the new environment and press **Add Variable** twice, to add these two variables:

   | Key | Value | Sensitive |
   |---|---|---|
   | `username` | the login name or email of a test user of your app | no |
   | `password` | that user's password | **yes**: the value is masked in Keycase |

   The keys must be exactly `username` and `password` (capital letters don't matter).
   Keycase refuses to start a discovery if one is missing or empty.

Good to know:

- **Use a test user, not your personal account.** With "Yes, it may create test data", the
  agent adds items as this user.
- **The AI never sees the values.** It only writes `{{username}}` and `{{password}}`; the agent
  on your computer types the real values into your app's login form.
- **The new keywords use them later too.** The "Log In" keyword that discovery creates gets
  `{{username}}` and `{{password}}` as its example data, so it signs in with this environment
  when you run it in a flow.
- **Several apps or users?** Make an environment for each and pick the right one per discovery.

## Discover your app

1. If your app has a login, make sure its environment is ready (see
   [Your app's login](#your-apps-login)).
2. In your project, open **Keywords** and press **✨ Discover with AI**.
3. Fill in the form:
   - **Agent:** the agent you started. Keycase tells you if it can't be used, and why.
   - **App URL:** where your app starts, for example `https://test.myapp.com`.
   - **Login:** the environment with `username` and `password`, or
     *No login (public pages only)*.
   - **Is this a test environment?**
     - *No, only look:* it only reads, and fills no forms with data.
     - *Yes, it may create test data:* it may add items, all named "Discovery Test …".
       You can also allow it to delete, but only its own "Discovery Test" items.
   - **Focus (optional):** for example "customers and orders".
4. Watch it explore. When it proposes keywords, tick the ones you want and press **Write**.
5. The agent writes the code, runs every keyword against your app, and fixes what fails.
   The keywords that work appear in your project, with example data.

A discovery can take a while, depending on the size of your app. It counts toward your plan's
monthly number of AI discoveries.

## Where the code goes

The code is saved in `discovered/project-<id>/`, as one Python file per area (`auth.py`,
`customers.py`, …). It is ordinary [Playwright](https://playwright.dev/python/) code. You can
read it and change it:

- **Files you edit are never overwritten.** A later discovery puts its version next to
  yours, as `<file>.new`.
- **A later discovery keeps your earlier keywords.** If it doesn't define a keyword again, the
  keyword moves to `<area>_kept_<n>.py`.
- **The agent loads this folder on every start,** so it can also run these keywords in your
  normal Keycase flows.

## Safety

- **Only use it on apps you own or have permission to test.** The agent works in a real
  browser, just like a person would.
- **It never pays, sends, cancels or unsubscribes.** It may log out, once, at the end. It
  deletes or archives nothing except its own "Discovery Test" items, and only when you allowed
  it. While it checks the code it wrote, a guard in the browser enforces the same rules.
- **It runs code written by AI on your computer.** That is how it checks the keywords.
  `start.sh` and `start.cmd` switch this on (`KEYCASE_ALLOW_GENERATED_CODE=1`), so only
  start the agent on a computer where you accept that. The code only drives the browser, and
  you can read every file in `discovered/`.
- **"Yes, it may create test data" leaves test items in your app.** They are named
  "Discovery Test …", so you can find and remove them.
- **What goes to the AI.** The pages the agent visits, as text, with e-mail addresses and
  phone numbers masked. Your login values never: the agent types them itself. When a page does
  not change as expected, a screenshot of it goes along too. To turn screenshots off, add
  `KEYCASE_DISCOVERY_SCREENSHOTS=0` to `.env`. Use a test environment with made-up data.

## Update

Run the installer again. It installs the newest SDK and keeps your `.env` and `discovered/`.

## Troubleshooting

| Problem | What to do |
|---|---|
| `Python 3.10 or newer was not found` | Install Python from [python.org](https://www.python.org/downloads/). On Windows, tick "Add python.exe to PATH". Open a new terminal and run the installer again. |
| `Missing HTTP_URL, AGENT_TOKEN` | Fill in `.env` (install step 4). |
| `HTTP_URL must end in /api` | Add `/api` to your Keycase address. |
| The agent stops with a sign-in or token error | The token is mistyped, revoked or from another Keycase. Generate a new one (install step 3) and paste it into `.env` again. |
| `environment "…" needs the variables username and password` | Add both variables to that environment (see [Your app's login](#your-apps-login)), or pick *No login*. |
| You lost the token | It's shown only once. Generate a new one and revoke the old one under **AGENTS → Agent Tokens**. |
| The agent doesn't show up in the Discover form | Is the agent running? Is `HTTP_URL` your Keycase? Does the token include this project? |
| The form says the agent can't be used for discovery | Run the installer again. The agent needs the browser, and must be started with `start.sh` / `start.cmd`. |
| On Linux the browser doesn't start | `sudo .venv/bin/python -m playwright install-deps chromium` |
| `./install.sh: Permission denied` | `chmod +x install.sh start.sh`, or run `bash install.sh` |
| Windows asks whether to run the script | Choose Run. `install.cmd` doesn't change your PowerShell settings. |

## Uninstall

Delete this folder. Nothing was installed anywhere else (Playwright keeps its browser in your
user cache folder: `~/Library/Caches/ms-playwright`, `~/.cache/ms-playwright` or
`%LOCALAPPDATA%\ms-playwright`).

## License

MIT, see [LICENSE](LICENSE).

<a id="book"></a>

# Ember CMS | Local Operations Handbook

[Download PDF](Ember-Handbook.pdf) · [Architecture](#architecture) · [Startup](#startup) · [Reload test](#reload)

Run Ember on macOS, trace a request from browser to database, and diagnose startup failures without deleting your work.

<a id="architecture"></a>

# 01 · Trace a page save from browser to database

**Question** — What happens when a writer selects Save Page, and which parts of that page survive a rebuild?

## Follow one request

1. The browser sends the edited page to `<span class="editor-theme-code">127.0.0.1:6875</span>`. The loopback address points to the machine running the browser.
2. Docker forwards this port to port `<span class="editor-theme-code">8000</span>` on the **web** service. PHP runs the BookStack application, which checks the session and the writer’s permissions.
3. The application connects to MariaDB using the service name `<span class="editor-theme-code">db</span>`. The database stores the page record. The browser does not connect to MariaDB directly.
4. Ember displays the saved page at its own URL. Reload that URL to check whether the application can read the record back.

## What must survive a rebuild?

- **database** — MariaDB files at `<span class="editor-theme-code">/var/lib/mysql</span>`. Losing this volume can remove page records and users.
- **uploads** — Public files at `<span class="editor-theme-code">/app/public/uploads</span>`. Missing images with intact text can point to this volume.
- **storage** — Application files at `<span class="editor-theme-code">/app/storage</span>`, including private uploads and runtime data.

Keep the generated `<span class="editor-theme-code">.env</span>` private. It holds the application key and database password. A Git clone alone cannot restore your writing.

## Evidence and limits

The browser test covers creating and reading content. The service names, ports and volume paths come from the [versioned Mac launcher](https://github.com/timedilationv2/ember-cms/blob/71cc8b7d2b9387de0245c4949d9fb78b2eac2a0c/Start-Ember.command). Check the active Compose project before relying on those paths for recovery.

<a id="startup"></a>

# 02 · Diagnose a failed startup without losing content

**Use when** — Ember won’t open, reports a server error, or shows an empty library after a restart. Stop at the first failed check.

## 1. Identify the project

Start Docker Desktop. In Terminal, open the `<span class="editor-theme-code">EmberLocal</span>` folder beside the launcher you originally ran. Check the project before starting anything.

```
docker compose config --services
docker compose ps -a
```

Expect `<span class="editor-theme-code">db</span>` and `<span class="editor-theme-code">web</span>`. If Compose cannot find its configuration, locate the original `<span class="editor-theme-code">compose.yaml</span>`. If no containers are listed, check the selected Docker context and project before creating a new stack.

## 2. Match the symptom

**Both services stopped.** Start the existing containers. This avoids rebuilding the source.

```
docker compose start
docker compose ps
```

**Database unhealthy.** Read the database logs first. Look for disk space errors, failed initialization or permission errors. Wait for the database to report healthy before investigating the application.

```
docker compose logs --tail 50 db
```

**Web exited or HTTP 500.** Inspect the most recent web messages for a failed migration or connection error. If the database is healthy and the web process exited during startup, retry the web service once.

```
docker compose logs --tail 50 web
docker compose start web
```

**Connection refused.** Check the published port. For this launcher the expected result is `<span class="editor-theme-code">127.0.0.1:6875</span>`.

```
docker compose port web 8000
```

## 3. Confirm recovery

Open [this handbook](#book) and reload a saved page. If you see an empty installation, stop writing and check the mounted volumes against the [storage map](#architecture).

**Protect your data.** Avoid `<span class="editor-theme-code">docker compose down -v</span>` and volume pruning. Redact credentials from logs before sharing them. These recovery steps have not been tested against a stopped instance.

<a id="reload"></a>

# 03 · Test whether a saved page survives a reload

**Test CMS-01** · Signed-in writer · Local development instance · 17 December 2026

Use this check after changing the editor or rebuilding the web service. It tests the full save and read path without restarting the database.

## Procedure

1. Open a test book with permission to create pages. Create a page with a unique title, a heading, two separate lines of code and a link to another saved page.
2. Choose **Save Page**. Copy the published URL. An editor draft does not count as a saved page.
3. Navigate away, then open the copied URL in the same signed-in browser. Check the title, heading and both code lines.
4. Follow the internal link and confirm the destination title. Return to the book and verify the new title appears once.

## Recorded results

- **PASS · Create** — Ember assigned distinct page URLs to the [architecture walkthrough](#architecture) and [startup runbook](#startup).
- **PASS · Read** — Both URLs returned their saved content after navigating away. The runbook retained separate lines for the service list and container status commands.
- **PASS · Index** — The book listed both titles once.

## What this test leaves open

A successful reload cannot establish durability after a container replacement. Testing backup restoration requires an isolated copy. A signed-in administrator also cannot establish what a read-only user can edit.

If a check fails, record the URL, time, user role, expected result and actual result. Keep the original draft open if saving fails.
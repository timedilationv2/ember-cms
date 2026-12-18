# Ember CMS | Local operations handbook

Run a private documentation workspace on a Mac, publish a procedure and check that a reader can find it. Ember adds branding and a launcher to [BookStack](https://www.bookstackapp.com/). BookStack provides the editor, permissions, revisions and API. This guide covers the local development configuration.

## 01 · Start the workspace

Install Git and Docker Desktop with Compose v2. From a writable folder run

```bash
git clone --branch ember https://github.com/timedilationv2/ember-cms.git
cd ember-cms
bash Start-Ember.command
```

Wait for the launcher to open http://127.0.0.1:6875/login. On a fresh installation follow [BookStack's first login instructions](https://www.bookstackapp.com/docs/admin/installation/) and change the administrator password immediately. Use a separate account for everyday writing.

## 02 · Follow a page through the system

```mermaid
flowchart TD
    A[Browser on Mac] -->|127.0.0.1 port 6875| B[PHP web service · port 8000]
    B -->|Page text and revisions| C[MariaDB 11.4]
    C --> D[(database)]
    B --> E[(storage · application files)]
    B --> F[(uploads · public images)]
```

[Start-Ember.command](../Start-Ember.command) builds PHP 8.4 from EmberLocal/source, runs migrations and checks the login page. Binding to loopback keeps this development server local. The launcher preserves existing clones, so editing the outer checkout will leave the running application unchanged. Edit the inner clone and rerun the launcher to rebuild. Keep the same launcher directory because separate copies can generate different keys for the same Compose project.

## 03 · Publish a restart procedure

1. Create a book named **Operations** and a chapter named **Service recovery**. Restrict the book to the working group before saving sensitive drafts.
2. Add a page named **Restart Ember**. Include the symptom, the working directory, the command and a success check. Use the example below.
3. Save the page. Ask a second writer to follow it from a stopped workspace and record corrections in the next revision.
4. Give the intended reader role view access. Sign in as a test reader, search for **Restart Ember**, open the result and check that editing is unavailable. Check an unrelated account cannot open the restricted URL.

> **Restart Ember** — If the browser cannot connect after a Mac restart, start Docker Desktop. From the original EmberLocal folder run `docker compose start`. Run `docker compose ps` and open the login URL. If the containers are missing, rerun the launcher from its parent folder.

Review is a team convention. Saving a page can expose it immediately to anyone with access. Check all assigned roles and any page-level overrides when testing.

## 04 · Verify the API

Use a test account with API access and permission to view the book. Create a token in the account settings and load its ID and secret into TOKEN_ID and TOKEN_SECRET privately. Keep credentials out of screenshots and commits.

```bash
curl -fsS -H "Authorization: Token ${TOKEN_ID}:${TOKEN_SECRET}" \
  'http://127.0.0.1:6875/api/pages?count=5'
```

Expect a JSON object with data and total. The first five results may omit your page. Use its numeric ID with GET /api/pages/{id} to check the title directly. For authentication errors check token expiry and header format. For access errors check the token owner's role and book permissions. See the [route definitions](../routes/api.php).

## 05 · Diagnose startup failures

Run these checks from the original EmberLocal folder.

| Symptom | First check | Next action |
| --- | --- | --- |
| Docker unavailable | `docker info` | Start Docker Desktop and wait for the engine. |
| Port already allocated | `lsof -nP -iTCP:6875 -sTCP:LISTEN` | Identify the listener before stopping anything. |
| Login never opens | `docker compose logs --tail 50 web db` | Look for database readiness or migration errors. Preserve the logs privately. |
| Old interface after rebuild | `git -C source status -sb` | Confirm the edited file belongs to the inner clone. |

## 06 · Rehearse recovery

Stop writes with `docker compose stop web`. Save a consistent MariaDB dump and copies of both file volumes, the original .env and compose.yaml in encrypted storage. Record the source commit with `git -C source rev-parse HEAD`. Resume with `docker compose start web` once the backup succeeds.

Restore on an isolated test machine using the same source revision and original key. Start the database alone, import the dump, restore storage and uploads with their ownership intact, then start the web service. Verify a known page, an image, an attachment and the reader restrictions. Record elapsed time and failures before relying on the backup. Never use `docker compose down -v` as a restart command.

[BookStack recovery reference](https://www.bookstackapp.com/docs/admin/backup-restore/) · [Repository](https://github.com/timedilationv2/ember-cms)

Scope — Written from the launcher and source routes. The procedures are a verification plan. A live restore has not been certified.
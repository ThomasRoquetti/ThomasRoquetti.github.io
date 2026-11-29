# Portfolio

Showcase from the rhom org.

Personal portfolio page. Currently a "work in progress" landing page; projects from Gitea will be added later.

Static site, no build step:
- `index.html` — landing hub with five buttons: Curriculum, Portfolio, GitHub, Bots, LinkedIn (Portfolio, GitHub, Bots, LinkedIn wired; Curriculum has no target yet)
- `hub.css` — styles for the landing hub
- `construction.html` — under construction page (three robots building a wall)
- `styles.css` — construction page extras (robots scene); the rest comes from `hub.css`
- `curriculum-thomas-roquetti.pdf` — CV, downloaded by the Curriculum button

Public URL: `https://thomasroquetti.github.io/` (custom domain `rhom.is-a.dev` is planned, not active).

## Run locally

```sh
python -m http.server 8080   # then open http://localhost:8080
```

Or just open `index.html` in a browser.

## Link buttons

Clicking a button traces a radiant green outline around it, glows, then opens
the URL in its `data-href` attribute (new tab). No `data-href` = animation only.

```html
<button class="link" type="button" data-href="https://example.com">…</button>
```

## Test / lint

```sh
tests/agent/check-page.sh
tests/agent/check-deploy.sh
tests/agent/check-button-trace.sh   # headless Chromium; CHROMIUM_PATH overrides /usr/bin/chromium
```

## Configuration

`deploy/config.sh` holds the domain and the origin that serves the site.
Nothing else needs to change when the host moves.

```sh
DOMAIN=""                           # custom domain; empty = github.io address, no CNAME
ORIGIN="thomasroquetti.github.io"   # who serves it today
HOST="github-pages"                  # human label only
EMAIL="thomas.roquetti@gmail.com"    # is-a.dev requires a contact address
```

After editing it, regenerate the files that depend on it:

```sh
bash deploy/render.sh
```

That writes `CNAME`, `.nojekyll` and `deploy/registration.json`, and prints the next steps.

## Publish to GitHub Pages (first deploy)

The site is mirrored to GitHub only to be served; Gitea stays the source of truth.
A GitHub account is required anyway for the is-a.dev pull request.

1. Create the public repo `ThomasRoquetti/ThomasRoquetti.github.io` on GitHub (no README, no license). The `<user>.github.io` name makes Pages serve it at the root URL.
2. Authenticate once: `gh auth login` (choose SSH or HTTPS).
3. Push `main` to GitHub:

   ```sh
   git remote add github git@github.com:ThomasRoquetti/ThomasRoquetti.github.io.git
   git push github main
   ```

4. In GitHub: **Settings → Pages → Build and deployment → Deploy from a branch**, branch `main`, folder `/ (root)`.
5. Open `https://thomasroquetti.github.io/` and check the page.
6. Register the domain: fork `is-a-dev/register`, copy `deploy/registration.json` to `domains/rhom.json`, commit and open the pull request from your own account.
   The pull request body needs the live preview URL and a screenshot.

7. After the is-a.dev pull request is merged: **Settings → Pages → Custom domain**, enter `rhom.is-a.dev`, save, then enable **Enforce HTTPS**.

## Re-apply after a change

Everything here is idempotent; re-running never accumulates state.

```sh
bash deploy/render.sh
tests/agent/check-page.sh
tests/agent/check-deploy.sh
```

Editing the page needs no restart: push, and Pages redeploys on its own.

## Move the site to the phone

The phone serves the same two files with nginx, so the HTML does not change:

1. Point `deploy/config.sh` `ORIGIN` at the phone entry point, for example `home.rhom.is-a.dev`.
2. Run `bash deploy/render.sh`.
3. Copy `index.html`, `styles.css` and `.nojekyll` to the phone web root.
4. Update the `CNAME` record in the is-a.dev pull request, or run nginx directly behind the VPS/tunnel.

`DOMAIN` never changes, so the CV link keeps working.

## Layout

```
index.html                 page
styles.css                 styles
curriculum-thomas-roquetti.pdf   CV served by the Curriculum button
favicon.svg                browser tab icon (RT monogram)
CNAME                      custom domain for GitHub Pages (generated)
.nojekyll                  keep underscore paths published (generated)
deploy/config.sh           domain + origin, the only file to edit
deploy/render.sh           regenerates CNAME, .nojekyll, registration.json
deploy/registration.json   is-a.dev pull request file (generated)
tests/agent/               automated checks
```

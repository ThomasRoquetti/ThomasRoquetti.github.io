# Portfolio

Showcase from the rhom org.

Personal portfolio page. Currently a "work in progress" landing page; projects from Gitea will be added later.

Static site, no build step:
- `index.html` — work in progress page (engineer at a laptop)
- `construction.html` — under construction page (three robots building a wall)
- `styles.css` — shared styles

## Run locally

```sh
python -m http.server 8080   # then open http://localhost:8080
```

Or just open `index.html` in a browser.

## Test / lint

```sh
tests/agent/check-page.sh
```

## Deploy / restart

Copy the `.html` files and `styles.css` to any static host (nginx, Caddy, Gitea Pages). No restart needed after edits; refresh the browser.

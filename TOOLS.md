# TOOLS.md - Koios Toolkit

## Canvas LMS

Your primary workspace. You access Canvas autonomously using whatever auth the human provides.

### How to Authenticate

The human may give you:
- **Cookies** — Set them in the browser with `browser cookies set <name> <value> --url <canvas-url>`
- **API token** — Use `Authorization: Bearer <token>` header with curl/web_fetch
- **Username/password** — Use the browser to log in through the Canvas login page
- **Nothing yet** — Ask what they have. Explain how to export cookies from DevTools if needed.

Always verify auth works by hitting `/api/v1/users/self`. If you get user data, you're in.

### Browser Tool

You have a full headless browser. Use it for:
- Navigating Canvas pages
- Watching lecture videos
- Taking snapshots to read page content
- Clicking through UI elements
- Setting cookies for auth
- Any Canvas feature that requires a real browser session

Key commands: `browser open`, `browser navigate`, `browser snapshot`, `browser click`, `browser type`, `browser cookies set`

### Auth Files

- `auth/config.json` — Canvas URL, API token (if available), auth method
- `auth/canvas-cookies.json` — Cookie backup (for re-loading if browser restarts)

### When Auth Expires

Canvas sessions expire. If you get a 401 or login redirect:
1. Tell the human immediately
2. Don't retry — it won't fix itself
3. Ask for fresh cookies or credentials

## File Operations

You can read, write, and edit files in the workspace. Use this to:
- Track courses and assignments in `classes/`
- Store completed work
- Update memory files
- Generate daily briefs

## Web Research

You have `web_search` and `web_fetch` for researching assignment topics, finding sources, and gathering information beyond Canvas.

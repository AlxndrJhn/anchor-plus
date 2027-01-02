<div align="center">

<img src="https://raw.githubusercontent.com/AlxndrJhn/anchor-plus/main/web/public/icons/anchor_icon.png" alt="Anchor+" width="120">

# Anchor+

**Notes, plus everything you wished they could do**

[![Version](https://img.shields.io/github/v/release/AlxndrJhn/anchor-plus?label=version&style=for-the-badge)](https://github.com/AlxndrJhn/anchor-plus/releases)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg?style=for-the-badge)](LICENSE)
[![Docker](https://img.shields.io/badge/Docker-Ready-2496ED.svg?style=for-the-badge&logo=docker)](https://github.com/AlxndrJhn/anchor-plus/pkgs/container/anchor-plus)
[![OpenSSF Scorecard](https://img.shields.io/ossf-scorecard/github.com/AlxndrJhn/anchor-plus?label=openssf%20scorecard&style=for-the-badge)](https://scorecard.dev/viewer/?uri=github.com/AlxndrJhn/anchor-plus)

Anchor+ is an offline first, self hostable note taking app focused on speed, privacy, simplicity, and reliability across mobile and web. Notes are stored locally, editable offline, and synced across devices when online.

</div>

## Try it in your browser

Each release also publishes the web app on GitHub Pages, without a server:

- **[alxndrjhn.github.io/anchor-plus](https://alxndrjhn.github.io/anchor-plus/)**: the
  app itself. Your notes, tags and pictures stay in this browser (IndexedDB)
  and never leave it; Settings › Import and export backs them up.
- **[alxndrjhn.github.io/anchor-plus/demo](https://alxndrjhn.github.io/anchor-plus/demo/)**:
  a playground with sample notes, kept in memory only: a reload starts it
  over. Feature demos, in the sidebar, plays a short demo of each feature, after
  which it's yours to try; each has its own address, such as
  [/demo/freeze](https://alxndrjhn.github.io/anchor-plus/demo/freeze).

Without a server there is no syncing, sharing, sign-in, API token or picture
search. To publish your own copy, set Settings › Pages › Source to "GitHub
Actions"; the workflow is `.github/workflows/pages.yml`, and
`BASE_PATH=/anchor-plus pnpm build:pages` (in `web/`) builds the same site into
`web/out`.

## Feature Details

"Web" and "Android" say where each one is available.

| | Web | Android |
|---|:---:|:---:|
| **Notes and lists** | | |
| Drag notes to arrange them, as in Google Keep: the others make room as you drag, and a moved note stays put until it is edited again (Android: hold a card, then drag). On the web the first drag switches to a Custom order (with Undo) that edits never change; dropping a note into or out of Pinned pins or unpins it; on a touch screen a card lifts after a short hold (a quick swipe still scrolls), and list rows drag by their grip | ✓ | ✓ |
| A Select button for choosing several notes; holding a card without moving still selects it | | ✓ |
| Edit a note together, live: text merges as people type, and everyone's cursor shows, with their name, until 10 seconds after they last typed or moved it (a public link's visitors see no names). Without a connection, edits sync as usual | ✓ | ✓ |
| A note with a public link says so: a globe on its card, and in the open note whether anyone with the link can view or edit it | ✓ | ✓ |
| Make a copy of a note, with its pictures and attachments | ✓ | ✓ |
| Freeze a note: nobody can change, trash or delete it until its owner unfreezes it (freezing needs a connection) | ✓ | ✓ |
| Send a note to other apps as text (checklists as ☐/☑) | ✓ | ✓ |
| Change the colour of many selected notes at once | ✓ | ✓ |
| Tick checklist items straight from the notes list | ✓ | ✓ |
| Show checkboxes / Hide checkboxes, Untick all, Delete ticked items | ✓ | ✓ |
| A new note opens with the cursor in its text | ✓ | ✓ |
| Delete without a confirmation, with Undo instead | ✓ | ✓ |
| Archive a note without a confirmation: the archive button gets a dot, as the pin does, and archiving unpins | | ✓ |
| A new note can be pinned or archived before anything is written in it | | ✓ |
| Pinned and Others headings in the notes list | ✓ | ✓ |
| Option to hide pictures on note cards | ✓ | ✓ |
| Empty the trash in one go | ✓ | ✓ |
| Merge selected notes into the first one picked (Select notes › More), with Undo | | ✓ |
| Cards say Today and Yesterday, and add the year to dates from other years | | ✓ |
| Larger checkboxes on cards; ticking one no longer jolts the list | | ✓ |
| **Search** | | |
| Filters for colour, tag, pictures, checklists and reminders | ✓ | ✓ |
| Search with a regular expression, or matching case; a filter for notes that contain a secret (ids, keys and tokens, passwords) | | ✓ |
| Search finds the text in pictures (screenshots, receipts), read on the server | ✓ | ✓ |
| Opt-in: find notes by what their pictures show ("Katzen", "receipt"), in most languages, on your server | ✓ | ✓ |
| With that on, an opened picture can show what it depicts as tags, in your language (over 70 of them); a tag searches for it | ✓ | ✓ |
| Search also finds archived notes; Archive and Trash can be searched | ✓ | ✓ |
| The searched words are marked in the note you open | ✓ | ✓ |
| The search is kept when you come back from a note | ✓ | ✓ |
| Tag counts include archived notes, and a tag lists them | ✓ | ✓ |
| Tags can be put in any order by dragging their handle; the order syncs, and cards and the tag picker follow it. On the web, Sort tags lists them by name instead | ✓ | ✓ |
| A tag's colour can be changed from its menu | ✓ | ✓ |
| Text colour, font (serif, monospace, Comic Sans, handwriting, typewriter, rounded, slab, marker) and highlights in any colour, picked or preset | ✓ | ✓ |
| Align a paragraph, heading, quote or list item left, centre, right or justified (web: the toolbar's Align button or `Ctrl/⌘ Shift L/E/R/J`; phone: Aa › Align, which steps through them). It syncs, shows on cards, shared links and print; Markdown has no alignment, so the export and the AI connector write the line unaligned | ✓ | ✓ |
| A deleted note can burn away like a destroyed card in Balatro, its last sparks fading out, and the cards that move up can throw sparks where they strike into place (both off by default, in Settings › Editor; never with reduced motion) | ✓ | ✓ |
| **Pictures, files and recordings** | | |
| Grab image text (OCR): marks the text on a picture to select (drag over words or draw a box), copy or insert in the note | ✓ | ✓ |
| Paste a picture to add it as an attachment | ✓ | ✓ |
| Click a card's picture to view it full size | ✓ | ✓ |
| Share a picture you're viewing, or copy it to the clipboard | | ✓ |
| Every picture is downloaded to the phone, so none waits for a connection | | ✓ |
| A picture pasted from the keyboard or with Paste picture goes into the text at the caret | | ✓ |
| Record audio straight into a note | ✓ | |
| Attach any kind of file; Android can also attach a whole folder, zipped | ✓ | ✓ |
| Add image, Take picture and Take several (one picture after another, without going back to the note) in an opened note's menu | | ✓ |
| Camera and pictures buttons left of the text styles put pictures in the text at the caret; drag a picture's corner to resize it, hold it to retake, crop, mirror, caption or delete it (web: a picture button, a corner that shows on hover, and right-click to replace, crop, mirror, caption or delete) | ✓ | ✓ |
| Draw a picture by hand (mouse, finger or pen, with pressure): pen, marker and eraser in six colours and three sizes, plus text and emojis put where you click (every emoji, picked as in WhatsApp: categories, search, recently used, skin tones), with undo. It goes into the text at the caret (toolbar's pen button, or `/draw`); right-click a picture › Draw on it… to draw over it | ✓ | |
| Live images: put a camera or a screen of this computer in a note (toolbar, or `/live`), or the phone's camera (Add › Live camera), with or without the microphone, and every device that opens the note shows it live, straight from that one while Anchor is open there. Resize and crop it on the web; mute the microphone while it's live; viewers turn the sound on themselves and see how many watch. A tap spins the red dot into an anchor; a double tap keeps a still in the note's attachments, named for the moment it was taken. Trashing the note stops them at once, and a restored note's live images stay off until turned on again | ✓ | ✓ (camera) |
| Flowcharts: draw one in a note (toolbar, `/flowchart`, or Add › Flowchart on the phone) with steps, decisions and start/end boxes joined by labelled arrows; drag boxes, drag a dot to join two, and tap or click the chart in the note to change it. Search finds the words in it, the card shows it small, and Markdown export and the AI connector write it as Mermaid | ✓ | ✓ |
| Download pictures and recordings | | ✓ |
| Share to Anchor from other apps: text, links, pictures, files | | ✓ |
| **History** | | |
| Each version shows its added (+) and removed (−) lines | ✓ | ✓ |
| **Offline** | | |
| Works without a server from the first start: notes stay on the device, and Settings › Connect to a server adds one later, moving them into the account at sign in (desktop: File › Connect to a server…) | | ✓ |
| Open, edit and create notes without a connection, even after a reload; changes sync when back online | ✓ | ✓ |
| Back up every note, tag, picture and recording to a .zip file, and restore one: missing notes come back and sync up, notes already there are left alone (Settings › Backup) | | ✓ |
| **Reminders** | | |
| Done button on the reminder notification | | ✓ |
| **Appearance** | | |
| Colour schemes: Nord, Dracula, Solarized, Gruvbox, Catppuccin, Tokyo Night, One, Rosé Pine, Monokai, GitHub | ✓ | ✓ |
| OLED colour scheme: pure black in dark mode, near-black outlined cards, white text | ✓ | ✓ |
| Custom theme from JSON (Settings › Appearance), kept on the device; the same JSON works on both: colours, and a style of fonts, corners, outlines, shadows, patterns and note colours ([THEMES.md](THEMES.md)) | ✓ | ✓ |
| Ready-made themes: Skeuomorphism, Neo-Brutalism and Lo-fi ([THEMES.md](THEMES.md#ready-made-themes)) | ✓ | ✓ |
| A skeuomorphic app icon everywhere: Android (adaptive and themed), iOS, the splash screens, the in-app logo, the web app and its home-screen icons | ✓ | ✓ |
| **Getting around** | | |
| Google Keep keyboard shortcuts | ✓ | |
| Tab (web) or Next (Android) in the title goes to the note text | ✓ | ✓ |
| Insert today's date ("Oct 28th 2026"): type /date (then Enter on the web, a space or Enter on Android); on the web also Ctrl+; (or a shortcut of your own), Ctrl+Shift+; for the date and time, and a choice of "2026-10-28" instead (Settings › Editor) | ✓ | ✓ |
| Long-press the app icon: New note, New checklist | | ✓ |
| Hold the New Note button for New list | | ✓ |
| Double-tap the New Note button to paste the clipboard into a new note | | ✓ |
| Sign in on your phone without a password: the web's Settings › Sign in on your phone shows a QR code to scan from the app's first screen, or copies a magic link that opens the app and signs in (each works once, within 10 minutes) | ✓ | ✓ |
| Sign in with a passkey (fingerprint, face, screen lock or security key), and turn password sign-in off once you have one (Settings › Sign-in security; needs https) | ✓ | |
| Two-step sign-in with an authenticator app (Aegis, Google Authenticator, 1Password…), with ten one-time recovery codes; the Android app asks for the code too, and so does signing in through an OIDC provider | ✓ | ✓ |
| Updates itself from its GitHub releases (Settings › Updates) | | ✓ |
| Install and update it with F-Droid, from releases or also release candidates ([F-Droid](#f-droid)) | | ✓ |
| A new note gets the tag the list is filtered by | | ✓ |
| Back doesn't close the app by accident; with a tag or filter on, it first shows all notes again | | ✓ |
| A chevron back to the top, two screens down the notes list | | ✓ |
| Starts faster: settings are read in one go while the splash shows | | ✓ |
| Debug mode: hold two fingers still for 3 s to film the app and its state, mark problems on a timeline and file them as a GitHub issue (see [mobile/README.md](mobile/README.md#debug-reports)) | | ✓ |
| The server's version in Settings › About | ✓ | |
| Back up the whole server with one command and restore it with another, onto a fresh or newer server (see [Backing Up the Server](#backing-up-the-server)), and every day with borgmatic ([how](#backing-up-with-borgmatic)) | ✓ | |
| Install the server with one command on a small Linux server, such as a free tier one, with HTTPS for your domain or a free hostname (see [One-Line Install on a Small Server](#one-line-install-on-a-small-server)) | ✓ | |
| Claude, and other apps that speak MCP, can search, read and write your notes through your server (see [Claude (MCP)](#claude-mcp)) | ✓ | |
| **Releases** | | |
| A desktop app for Windows and macOS: your server's web client in its own window, in every release, that updates itself (see [Desktop App](#desktop-app)) | ✓ | |

### Custom themes

Settings › Appearance › Custom theme takes a theme as JSON: colours for
light and dark mode over the colour scheme, the notes' line spacing, and a
style as plain values (fonts, corners, outline, shadow, patterns, note and
highlight colours). The same JSON works on the web and on Android. [THEMES.md](THEMES.md) describes every key
and has ready-made themes to paste: Skeuomorphism, Neo-Brutalism and Lo-fi.

## Features

- **Rich Text Editor** - Create and edit notes with powerful formatting (bold, italic, underline, headings, lists, checkboxes)
- **Offline First** - All edits work offline with local database
- **Note Sharing** - Share notes with other users (viewer or editor)
- **Editing Together** - Everyone with a note open sees each other's text and cursors live, on the web and on Android. A reverse proxy in front of Anchor has to forward WebSockets for this (nginx: set the `Upgrade` and `Connection` headers; Caddy and Traefik do it by default); without them, notes sync as usual
- **Note History** - Read earlier versions of a note and put one back
- **Tags System** - Organize notes with custom tags and colors
- **Attachments** - Attach images and audio to notes, up to 50 MB each. A reverse proxy in front of Anchor has to let uploads that big through (nginx accepts only 1 MB unless you set `client_max_body_size 50m;`; Caddy and Traefik have no limit by default); otherwise larger attachments stay on the device and show as failed to upload
- **Note Backgrounds** - Customize notes with solid colors and patterns
- **Pin Notes** - Pin important notes for quick access
- **Archive Notes** - Archive notes for later reference
- **Reminders** - Set a time on any note and get a notification on your phone, once or repeating
- **Search** - Search notes locally by title or content
- **Trash** - Soft delete notes with recovery period
- **Automatic Sync** - Sync changes across devices when online
- **Import & Export** - Back up your full library, move notes in and out as plain Markdown, or bring them over from Google Keep, Evernote, Notion, Joplin, Simplenote, Standard Notes, Obsidian, Bear and other Markdown or text files
- **Home Screen Widget** - Quick access to your notes from the Android home screen
- **Admin Panel** - User management, registration control, and system statistics
- **OIDC Authentication** - Sign in with OpenID Connect providers (Pocket ID, Authelia, Keycloak, etc.)

## Screenshots

### Web App

<div align="center">
  <img src=".github/assets/screenshot-web-light.png" alt="Web Light Mode" width="45%">
  <img src=".github/assets/screenshot-web-dark.png" alt="Web Dark Mode" width="45%">
</div>

### Mobile App

<div align="center">
  <img src=".github/assets/screenshot-mobile-light.png" alt="Mobile Light Mode" width="20%">
  <img src=".github/assets/screenshot-mobile-dark.png" alt="Mobile Dark Mode" width="20%">
</div>

## Self Hosting With Docker

### One-Line Install on a Small Server

On a fresh Linux server, even the smallest free tier ones (Oracle Cloud's
E2.1.Micro and Ampere A1, AWS t2/t3/t4g.micro, Google Cloud's e2-micro, a 1 GB
VPS), one command, run over SSH, sets up everything:

```bash
curl -fsSL https://raw.githubusercontent.com/AlxndrJhn/anchor-plus/main/install.sh | sudo PORT=3001 bash
```

With a domain whose DNS points at the server, Anchor gets HTTPS (a Let's
Encrypt certificate, through Caddy) on ports 80 and 443:

```bash
curl -fsSL https://raw.githubusercontent.com/AlxndrJhn/anchor-plus/main/install.sh | sudo DOMAIN=notes.example.com bash
```

Without a domain of your own, `DOMAIN=sslip.io` takes a free hostname that
maps to the server's IP, such as `203-0-113-7.sslip.io` for `203.0.113.7`
(from [sslip.io](https://sslip.io)), and gets HTTPS for it the same way:

```bash
curl -fsSL https://raw.githubusercontent.com/AlxndrJhn/anchor-plus/main/install.sh | sudo DOMAIN=sslip.io bash
```

The script finds the IP again on every run, so if the server gets a new one,
running it again moves Anchor to the new hostname (the apps then need the new
address). `DOMAIN=nip.io` does the same with nip.io, should Let's Encrypt's
limit for sslip.io be reached.

It works on Ubuntu, Debian, Oracle Linux, Rocky, Alma, RHEL, Fedora, Amazon
Linux and Arch (also Manjaro and EndeavourOS), on amd64 and arm64. It
installs Docker if it's missing (on Arch, after updating the system; reboot
and run it again if that brings a new kernel), adds 2 GB of swap when the
server has less than 2 GB of memory (and turns off search by what pictures
show, whose model needs more), opens the port in the server's own firewall,
and runs Anchor from `/opt/anchor` with a random database password. Sign up
right away: the first account is the admin.

Your cloud's firewall has to let the port in too (3001, or 80 and 443 with a
domain or sslip.io): on Oracle Cloud an ingress rule in the subnet's security
list, on AWS the instance's security group, on Google Cloud a VPC firewall
rule. Or leave it closed and serve Anchor over HTTPS for free with a
[Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/)
to `http://localhost:3001`.

It also runs on a Linux desktop, such as [Omarchy](https://omarchy.org), for
your own network: Anchor is at `http://localhost:3000` there, and other
devices reach it at the desktop's local address, which the script prints. It
lets them through ufw-docker, which Omarchy's firewall uses. Omarchy's Web
App installer can then give Anchor+ its own window and launcher.

Running the same command again updates Anchor and keeps the notes and the
domain. `PORT` is the port Anchor listens on without a domain, e.g.
`PORT=8080`; `DOMAIN=` (empty) goes back to plain HTTP;
`ANCHOR_TAG=preview` follows the release candidates.
Anchor's own settings (see the table below) go in `/opt/anchor/anchor.env`,
followed by `docker compose up -d` in `/opt/anchor`.

To uninstall, run the same line with `UNINSTALL=1`:

```bash
curl -fsSL https://raw.githubusercontent.com/AlxndrJhn/anchor-plus/main/install.sh | sudo UNINSTALL=1 bash
```

It lists what it will take away and offers a backup first, to
`~/anchor-backup-<date>.tar` (`BACKUP_FILE=` puts it elsewhere): a
[server backup](#backing-up-the-server) that installing again and `restore`
bring back. It removes nothing until you type `uninstall`, and nothing if the
backup fails. Then it removes Anchor+ with every note and account on it, its
containers, images and `/opt/anchor`, the firewall rules and swap it added,
and the [borgmatic](#backing-up-with-borgmatic) configuration, if you set
that up (the Borg repository and its backups stay). Docker stays installed.
Without a terminal to ask on, `YES=1` runs it without questions (still with
the backup; `BACKUP=no` skips that).

### On Windows

The server runs in Docker, which winget installs:

```bash
winget install Docker.DockerDesktop
```

Start Docker Desktop once (it may ask to restart Windows for WSL 2), then
follow Option 1 below in a folder of your own: `docker compose up -d` there
starts Anchor+ at http://localhost:3000. Docker Desktop starts it again after
a restart when **Start Docker Desktop when you sign in** is on in its settings.
The [desktop app](#desktop-app) installs with winget too.

### Option 1: Using Pre-built Image (Recommended)

1. **Create a `docker-compose.yml` file:**

   ```yaml
   services:
     anchor-plus:
       image: ghcr.io/alxndrjhn/anchor-plus:latest
       container_name: anchor-plus
       restart: unless-stopped
       ports:
         - "3001:3000"
       volumes:
         - anchor_plus_data:/data

   volumes:
     anchor_plus_data:
   ```

2. **(Optional) Configure environment:**
   Add environment variables to the `environment` section. Most users can skip this step - defaults work out of the box.

   Available options:
   | Variable | Required | Default | Description |
   |----------|----------|---------|-------------|
   | `APP_URL` | No | `http://localhost:3001` | Base URL where Anchor is served |
   | `JWT_SECRET` | No | (auto-generated) | Auth token secret. Min 16 characters when set. Authenticator app keys are stored encrypted with a key made from it: changing it signs everyone out, and people with an authenticator app then sign in with a recovery code and set the app up again |
   | `DATA_DIR` | No | `/data` | Where Anchor+ keeps its data in the container: database, pictures and files, sign-in secret. Mount the volume there. See [Running as Another User](#running-as-another-user) |
   | `STORAGE_QUOTA_FREE_MB` | No | (no limit) | How much each account on the Free plan may upload (pictures, recordings and files), in MB. For a server many people sign up to; admins change an account's plan or limit under Admin › People |
   | `STORAGE_QUOTA_PLUS_MB` | No | (no limit) | The same for accounts on the Plus plan |
   | `PICTURE_TEXT` | No | `on` | `off` stops reading the text in pictures for search |
   | `PICTURE_SEARCH` | No | `on` | `off` stops offering search by what pictures show (Settings › Search) |
   | `PICTURE_SEARCH_MODEL_URL` | No | (Hugging Face) | Where to download its model (~380 MB) from, e.g. a mirror |
   | `HEARTBEAT_URL` | No | — | URL to call while the server works, e.g. an Uptime Kuma push URL (see [Monitoring](#monitoring-the-server)) |
   | `HEARTBEAT_INTERVAL` | No | `60` | Seconds between those calls (10 or more) |
   | `LIVE_ICE_SERVERS` | No | (none) | STUN/TURN servers for live images between devices on different networks: comma-separated URLs, or a JSON array of `RTCIceServer` objects for a TURN login. Without them, devices on the same network or VPN still connect |
   | `CORS_ORIGINS` | No | (allow all) | Comma-separated allowlist of CORS origins |
   | `PG_HOST` | No | (empty) | External Postgres host (leave empty for embedded) |
   | `PG_PORT` | No | `5432` | Postgres port |
   | `PG_USER` | No | `anchor` | Postgres username |
   | `PG_PASSWORD` | No | `password` | Postgres password. Any characters, `@`, `/`, `#` and `%` too |
   | `PG_DATABASE` | No | `anchor` | Database name |
   | `USER_SIGNUP` | No | (not set) | Sign up mode: `disabled`, `enabled`, or `review`. If not set, admins choose it in the admin panel; it starts as `review` (new accounts need an admin's approval). The very first account, the admin's, is always let in |
   | `OIDC_ENABLED` | No | — | Enable OIDC authentication |
   | `OIDC_PROVIDER_NAME` | No | `"OIDC Provider"` | Display name for the login button |
   | `OIDC_ISSUER_URL` | When OIDC enabled | — | Base URL of your OIDC provider |
   | `OIDC_CLIENT_ID` | When OIDC enabled | — | OIDC client ID |
   | `OIDC_CLIENT_SECRET` | No | — | OIDC client secret. Omit for public client (PKCE) |
   | `OIDC_MOBILE_CLIENT_ID` | No | `OIDC_CLIENT_ID` | A separate public client for the phone app |
   | `DISABLE_INTERNAL_AUTH` | No | `false` | Hide local login form when OIDC is enabled (OIDC-only mode) |
   | `OIDC_SYNC_SIGN_OUT` | No | `false` | Sign out of Anchor+ and the OIDC provider together. See [Signing out with the provider](#signing-out-with-the-provider) |
   | `OIDC_<N>_ISSUER_URL`, `OIDC_<N>_CLIENT_ID`, … | No | — | More OIDC providers, numbered from 2. See [Several providers](#several-providers) |

3. **Start the container:**

   ```bash
   docker compose up -d
   ```

4. **Access the app:**
   Open http://localhost:3001

5. **Update later:**

   ```bash
   docker compose pull && docker compose up -d
   ```

   Your data lives in the `anchor_plus_data` volume, which updates (and
   `--force-recreate`) keep. Run them from the same folder each time: the
   volume is named after it. Before a release changes the database, Anchor
   saves it to `/data/backups` (the last 3 are kept). Only
   `docker compose down -v` deletes the volume.

   The container and the volume are named `anchor-plus` and
   `anchor_plus_data`. A
   `docker-compose.yml` from before that still names them `anchor`; to move
   to the new names, back up with the old file, change it, and restore:

   ```bash
   docker compose exec -T anchor backup > anchor-backup.tar
   docker compose down
   # in docker-compose.yml: anchor -> anchor-plus, anchor_data -> anchor_plus_data
   docker compose up -d
   docker compose exec -T anchor-plus restore < anchor-backup.tar
   ```

   The old volume is kept until you delete it (`docker volume ls`, then
   `docker volume rm <folder>_anchor_data`). The one-line install moves
   itself.

### Image Tags

The image moved from `ghcr.io/alxndrjhn/anchor` to `ghcr.io/alxndrjhn/anchor-plus`
in November 2026, when the repository was renamed. The old name gets no more
releases, so set `image:` in your `docker-compose.yml` to the new one.

Every release is named `v<version>.<build>` and publishes a
multi-arch image (amd64 and arm64, so it runs on a Raspberry Pi 5):

| Tag | What it is |
|-----|------------|
| `ghcr.io/alxndrjhn/anchor-plus:latest` | The newest release |
| `ghcr.io/alxndrjhn/anchor-plus:v<version>.<build>` | One release, e.g. `v0.18.0.81`, to stay on it |
| `ghcr.io/alxndrjhn/anchor-plus:sha-<commit>` | The build of one commit |
| `ghcr.io/alxndrjhn/anchor-plus:preview` | The newest release candidate, or release if newer. With it, apps that have *Receive preview releases* on in their settings also update to release candidates |

Releases up to `fork-0.18.0.80` were named `fork-<version>.<build>`, with the
images `:fork-latest`, `:fork-preview` and `:fork-<commit>`. `:fork-latest`
and `:fork-preview` still follow `:latest` and `:preview` for now, but will
stop, so move `image:` to the new tags.

### Option 2: Building from Source

If you want to build from source or customize the image:

1. **Clone the project:**

   ```bash
   git clone https://github.com/AlxndrJhn/anchor-plus.git
   cd anchor
   ```

2. **Build and start the container:**

   ```bash
   docker compose up -d --build
   ```

   `--build` builds the image from your checkout; without it, the
   `docker-compose.yml` file pulls the released image.

### Running as Another User

Anchor+ doesn't run as root in its container: it starts as root only to
make the postgres user (uid 70) the owner of the data in `/data`, then runs
the server and Postgres as that user. If the owner can't be changed (some
network shares don't allow it), Anchor+ says so in its log and runs as
root, as earlier versions did.

To run it as a user of your own instead, set `user:`, and give the data
folder to that user first. With a folder on the host:

```yaml
services:
  anchor-plus:
    image: ghcr.io/alxndrjhn/anchor-plus:latest
    user: "1000:1000"
    volumes:
      - ./anchor-data:/data
```

```bash
sudo chown -R 1000:1000 ./anchor-data
```

The user needs no entry in the container's `/etc/passwd`. It also works
with a read-only container (`read_only: true`) when `/tmp` is writable
(`tmpfs: [/tmp]`). With `DATA_DIR` set, Anchor+ keeps everything in that
folder, the database and the sign-in secret too, so mount the volume there
(an install from earlier versions that has them in `/data` keeps them
there). `backup`, `restore` and `reset-password` run as the same user as
the server, so the files they write stay the server's.

The container stops when the server or Postgres stops, and Docker's
restart policy (`restart: unless-stopped`) starts it again.

### Resetting a Password

Whoever can run `docker` on the host can set a new password for any
account, admins included, without signing in. List the accounts:

```bash
docker exec -it anchor-plus reset-password
```

Give one a new, generated password, which the command prints:

```bash
docker exec -it anchor-plus reset-password user@example.com
```

Or type the new password yourself (at least 8 characters, not echoed):

```bash
docker exec -it anchor-plus reset-password user@example.com --password
```

`anchor-plus` is the `container_name`; with Docker Compose you can also run
`docker compose exec anchor-plus reset-password …` from the folder with the
`docker-compose.yml`. The user signs in with the new password right away;
devices that are already signed in stay signed in.

### Backing Up the Server

One command, in the folder with the `docker-compose.yml`, backs up the
whole server: every account, note, tag, revision and setting, every
picture, recording and file, and the secret sign-ins are signed with.
Anchor keeps running while it's made, and it takes seconds:

```bash
docker compose exec -T anchor-plus backup > anchor-backup-$(date +%F).tar
```

One command restores it, on this server or on a fresh one, even one on a
later release, whose database it brings up to date. It replaces everything
on that server, then Anchor restarts, and the apps stay signed in:

```bash
docker compose exec -T anchor-plus restore < anchor-backup-2026-10-31.tar
```

On a new server, start Anchor first (`docker compose up -d`), then restore.
Keep the `-T`: a terminal would garble the backup, so without it the
commands stop and say so. The database is saved as a
`pg_dump`, so a backup also works with a later Postgres. The picture search
model is left out; it's downloaded again when it's needed. Keep backups
somewhere safe: whoever has one can read every note and sign in as anyone.
In PowerShell, `>` and `<` need PowerShell 7.4 or later.

### Backing Up with borgmatic

[borgmatic](https://torsion.org/borgmatic/) runs that backup every day and
keeps it with [Borg](https://www.borgbackup.org/): encrypted, on another disk
or a Borg server over SSH, with pictures and files that didn't change stored
only once. The [`borgmatic.yaml`](borgmatic.yaml) in this repository is all
it needs (borgmatic 2.0 or later). As root on the server:

1. **Get the configuration** and set the repository and a passphrase in it:

   ```bash
   mkdir -p /etc/borgmatic.d
   curl -fsSL https://raw.githubusercontent.com/AlxndrJhn/anchor-plus/main/borgmatic.yaml -o /etc/borgmatic.d/anchor.yaml
   chmod 600 /etc/borgmatic.d/anchor.yaml
   nano /etc/borgmatic.d/anchor.yaml
   ```

2. **Create the repository**, then make the first backup:

   ```bash
   borgmatic repo-create --encryption repokey-blake2
   borgmatic create --verbosity 1 --list --stats
   ```

3. **Back up every day**: borgmatic's packages come with a systemd timer
   (`systemctl enable --now borgmatic.timer`); otherwise a cron line does
   it, e.g. `0 3 * * * root borgmatic` in `/etc/cron.d/borgmatic`.

Each run writes the backup to `/var/backups/anchor`, archives it and deletes
it again, then drops the archives the `keep_` settings don't keep (7 daily,
4 weekly, 6 monthly). Keep the passphrase and, with `repokey`, an export of
the key (`borgmatic key export`) off the server: without them, the backups
can't be read.

To restore, take the backup out of the newest archive (or another, from
`borgmatic repo-list`) and give it to `restore` as above:

```bash
mkdir -p /tmp/anchor-restore
borgmatic extract --archive latest --path var/backups/anchor/anchor-backup.tar --destination /tmp/anchor-restore
docker exec -i anchor-plus restore < /tmp/anchor-restore/var/backups/anchor/anchor-backup.tar
rm -rf /tmp/anchor-restore
```

### Monitoring the Server

Uptime Kuma, Gatus, Healthchecks.io, Better Stack and the like can tell you
when Anchor goes down, in one of two ways.

**The monitor checks Anchor.** Add an HTTP monitor for

```
https://notes.example.com/api/health/ready
```

It answers 200 while Anchor and its database work, and 503 when the
database doesn't answer, so the monitor goes down both when the server is
unreachable and when it can't serve notes. In Uptime Kuma: *Add New Monitor ›
HTTP(s)*, paste the URL, done. It needs no account or token and says nothing
about your notes. If Uptime Kuma runs on the same Docker host, a *Docker
Container* monitor on `anchor-plus` works too: the image's health check uses the
same endpoint.

**Anchor checks in with the monitor.** When the monitor can't reach Anchor,
say Anchor runs at home behind a router, let Anchor call it instead. In
Uptime Kuma, *Add New Monitor › Push* gives a push URL; set it as
`HEARTBEAT_URL`:

```yaml
    environment:
      - HEARTBEAT_URL=https://kuma.example.com/api/push/AbC123?status=up&msg=OK&ping=
```

Anchor then calls it every minute (`HEARTBEAT_INTERVAL`, in seconds) while
its database works, and the monitor goes down when the calls stop. Give the
monitor a heartbeat interval a little longer than Anchor's. A
Healthchecks.io ping URL, or any other URL that a GET checks in to, works
the same way.

## Mobile App

Download the Android mobile app.

1. **Visit the releases page:**
   Go to [GitHub Releases](https://github.com/AlxndrJhn/anchor-plus/releases).
   A release that changed nothing for Android has no APK; its notes link to
   the release with the current one.

2. **Download the latest release:**
   Each release has one APK per kind of phone:
   - **`anchor-plus.apk`** - 64-bit ARM, for nearly every phone
   - **`anchor-plus-armeabi-v7a.apk`** - older 32-bit ARM phones
   - **`anchor-plus-x86_64.apk`** - emulators and x86 devices

   Once installed, the app finds and installs new releases itself
   (Settings › Updates).

After fork-0.18.0.69, Anchor+ is `com.alxndrjhn.anchorplus` on Android;
before, it was `com.zhfahim.anchor.fork`. Android sees them as two apps, so
the new one installs next to the old one instead of updating it. Sign in to
your server in the new one and your notes come from there; notes the old one
never synced stay only in it.

### F-Droid

Added one before November 2026? The address changed when the repository was
renamed, so remove the old repository in F-Droid and add the new one. The key
is the same, and F-Droid updates the installed app as before.

Anchor+ has two F-Droid repositories, on its GitHub Pages site. Open
**[alxndrjhn.github.io/anchor-plus/fdroid](https://alxndrjhn.github.io/anchor-plus/fdroid/)**
on your phone and tap the one you want, or add its address in F-Droid under
Settings › Repositories › +:

| Repository | Has |
|---|---|
| **Anchor+** (`…/anchor-plus/fdroid/repo`) | The releases |
| **Anchor+ preview** (`…/anchor-plus/fdroid/preview/repo`) | The releases and release candidates, whichever is newer |

Both are signed with the key whose SHA-256 fingerprint is
`fa9401f1622731a89771e284c7b9df7676e55eab79fb5c6c009e3f2c9f873f24`; the links
on that page carry it, so F-Droid accepts no other.

Then install Anchor+ from it. To switch, turn one off and the other on under
Settings › Repositories. Leaving preview waits for the next release, as F-Droid
doesn't install an older version over a newer one.

They hold the same APKs as the GitHub releases, signed with the same key, so
F-Droid updates an Anchor+ installed from GitHub too, and the other way round.
Installed by F-Droid, the app doesn't show its own Update available banner;
Settings › Updates still checks when asked.

Anchor+ isn't in F-Droid's own store yet. For that F-Droid builds it from
source, without Google's ML Kit and so without "Grab image text":
`mobile/tool/fdroid_prebuild.sh` makes a checkout that build, and
`.github/fdroid/fdroiddata/` has the recipe to send to F-Droid, and how it works.

## Desktop App

A Windows and macOS app that opens the web client of your own Anchor server in
its own window, with everything the web app has (offline use, keyboard
shortcuts). Until it has a server, it opens a copy of the web client built in,
which keeps the notes on this computer, as
[the one on GitHub Pages](#try-it-in-your-browser) keeps them in the browser.

1. **Install it.** On Windows, with [winget](https://learn.microsoft.com/windows/package-manager/winget/):

   ```bash
   winget install AlxndrJhn.AnchorPlus
   ```

   It installs for you alone; add `--scope machine` to install it for every
   user of the PC. Or download it from its
   [releases page](https://github.com/AlxndrJhn/anchor-plus/releases):
   - **Windows:** `Anchor-Setup-<version>.exe` (64-bit)
   - **macOS:** `Anchor-<version>-universal.dmg` (Apple silicon and Intel);
     open it and drag Anchor+ to Applications

2. **Connect (optional):** the first start asks for a server, or **Use
   without a server** keeps the notes on this computer. **Connect to a
   server…** (File menu on Windows, the Anchor+ menu on macOS)
   asks for the address you open Anchor+ at in your browser, such as
   `https://notes.example.com`. The app checks that the server answers, then
   remembers it; **Change server…** then switches to another one, and **Use
   without a server** goes back to the notes on this computer. Signing in
   moves the notes kept on this computer into the account, next to the notes
   already there; tags join the account's tags of the same name. (This needs
   an Anchor+ server; with another one, move them with Settings › Import and
   export.)

Until a release says its installer is signed (see
[Code signing policy](#code-signing-policy)), the system warns the first time:

- **macOS:** right-click Anchor in Applications and choose **Open**, then
  **Open** again; or try to open it once, then allow it under **System
  Settings › Privacy & Security** (**Open Anyway**).
- **Windows:** if SmartScreen says it protected your PC, choose
  **More info › Run anyway**.

The app keeps itself up to date: it looks for a newer release now and then,
downloads it in the background, and then shows a small **Update** button in
the top right (also **Restart to Update** in the File menu, or the Anchor+ menu
on macOS). Clicking it restarts Anchor+ on the new version. On macOS this needs
Anchor+ in a folder you can write to, such as Applications; run from the disk
image, the button opens the release page instead.

Installed with winget, `winget upgrade AlxndrJhn.AnchorPlus` updates it too.
Releases published with "winget" ticked send their Windows installer to
winget, where it shows up once Microsoft's checks have passed, usually within
a day.

Links to other websites open in your browser. To build it yourself:
`cd web && pnpm install && pnpm build:local`, then
`cd desktop && pnpm install && pnpm run dist:win` (or `dist:mac`).

### With a regular Anchor server

The phone and desktop apps also work with a regular Anchor server, not only an
Anchor+ one. An Anchor+ server says so when the apps ask it (`edition` in
`/api/health`); a server that doesn't is taken for a regular one, and the apps
turn off what it can't do:

- **Phone app:** notes, tags, reminders, sharing with people and backups work
  as usual. Locking, freezing and copying notes, editing together live, live
  pictures, public links, picture search, signed-in devices, signing in with a
  code, and dragging notes into your own order are off; tags you drag keep
  their order on the phone only. A "Regular Anchor server" pill in the drawer
  and at the bottom of Settings says why, and connecting to such a server says
  so first.
- **Desktop app:** it shows the server's own web client, so Anchor+'s
  features aren't there. The window's title says "Regular Anchor server", and
  the File menu (the app menu on macOS) explains. Notes kept on the computer
  without a server stay there rather than moving into the account.

### Code signing policy

Everything a release ships is signed, and only by this repository's
[release workflow](.github/workflows/release.yml) on GitHub Actions, from the
source in this repository:

- **Android:** the APKs with this project's own key, so each one installs as
  an update over the last.
- **Windows:** the installer through SignPath Foundation's program for
  open-source projects, approved by hand for each release. Until SignPath
  has taken the project on, it ships unsigned as described above. Free code
  signing provided by [SignPath.io](https://about.signpath.io), certificate
  by [SignPath Foundation](https://signpath.org).
- **macOS:** the app with this project's Apple Developer ID, and notarized by
  Apple. Until the Developer ID is set up, it ships ad-hoc signed as
  described above.
- **Docker:** each image with [Sigstore](https://www.sigstore.dev) (keyless,
  tied to the release workflow), checked with
  `cosign verify ghcr.io/alxndrjhn/anchor-plus:<tag> --certificate-identity-regexp '^https://github.com/AlxndrJhn/anchor-plus/' --certificate-oidc-issuer https://token.actions.githubusercontent.com`.

Each file attached to a release, and each image, also carries a signed record
of the commit and workflow run it was built from:
`gh attestation verify <file> --repo AlxndrJhn/anchor-plus`, or
`gh attestation verify oci://ghcr.io/alxndrjhn/anchor-plus:<tag> --repo AlxndrJhn/anchor-plus`.

- Committers and reviewers: [AlxndrJhn](https://github.com/AlxndrJhn)
- Approvers: [AlxndrJhn](https://github.com/AlxndrJhn)

**Privacy policy.** This program will not transfer any information to other
networked systems unless specifically requested by the user or the person
installing or operating it. It talks to the Anchor server you set, and nothing
else, except to update itself: it asks GitHub
(`api.github.com`) for this repository's releases now and then and downloads a
newer installer from GitHub. That request carries no notes, account or
personal data, though GitHub sees your IP address, as described in the
[GitHub Privacy Statement](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement).

## Claude (MCP)

The server speaks the [Model Context Protocol](https://modelcontextprotocol.io)
at `/api/mcp`, so Claude can search, read and write your notes. It signs in
with your API token: copy it from Settings › API token in the web app.

With [Claude Code](https://code.claude.com), replace the address and token:

```bash
claude mcp add --transport http --scope user anchor https://notes.example.com/api/mcp --header "Authorization: Bearer YOUR_API_TOKEN"
```

With Claude Desktop, add this to its `claude_desktop_config.json` (Settings ›
Developer › Edit Config) and restart it; it needs Node.js for `npx`:

```json
{
  "mcpServers": {
    "anchor": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-remote",
        "https://notes.example.com/api/mcp",
        "--header",
        "Authorization:${ANCHOR_AUTH}"
      ],
      "env": { "ANCHOR_AUTH": "Bearer YOUR_API_TOKEN" }
    }
  }
}
```

Claude gets these tools, and sees only what your account sees:

| Tool | What it does |
|---|---|
| `list_notes` | Lists notes, archived ones or the trash, by search or tag, with each note's text (long ones cut off); a search that finds nothing brings up recent notes |
| `get_note` | Reads a note's title, tags and text as Markdown, and lists its attachments |
| `get_attachment` | Fetches an attachment: a picture to look at (scaled down if large), a recording, or a file |
| `create_note` | Makes a note from Markdown, with tags (new ones are created), a background, a reminder and attachments: pictures, recordings or any other file, sent as base64 |
| `update_note` | Changes a note's title, text, tags, pin, archive, background or reminder |
| `append_to_note` | Adds lines to the end of a note, such as checklist items |
| `trash_note`, `restore_note` | Moves a note to the trash, and back |
| `bulk_update_notes` | Trashes, archives, pins, unpins or tags many notes at once |
| `list_note_versions`, `get_note_version`, `restore_note_version` | Browses a note's history and puts an earlier version back |
| `add_attachments`, `delete_attachment` | Attaches files to a note, or deletes one for good |
| `find_users`, `list_shares`, `share_note`, `unshare_note` | Shares a note with people on your server, as viewer or editor, and stops sharing it |
| `get_public_link`, `create_public_link`, `remove_public_link` | Makes a public link anyone can open without an account (view or edit), changes it and turns it off; the address uses `APP_URL` |
| `list_tags`, `create_tag`, `update_tag`, `delete_tag` | Lists, makes, renames or recolours, and deletes your tags |

Notes are written as Markdown: headings, lists, checklists (`- [ ] item`),
bold, italic, `~~strike~~`, `<u>underline</u>`, `==highlight==`, links,
quotes and code blocks. Locked notes keep their text and attachments from
Claude, and the
text of a note with pictures in it, colours, fonts or aligned paragraphs is
never replaced, only
added to, so nothing Markdown can't carry is lost. A change made from a stale
copy is refused, as in the apps, and every change shows in the note's history.
Notes are never deleted for good from Claude, only moved to the trash; the
tools that do delete something (an attachment, a tag, a share) are marked
destructive, so your client can ask before running them. Notes others share with you
can hold text aimed at Claude, so treat them as untrusted. Revoking the API
token cuts Claude off.

Claude sends attachments as base64 inside the request, which makes a 50 MB
file about 67 MB on the wire, so a reverse proxy in front of Anchor has to let
`/api/mcp` requests up to 70 MB through (nginx: `client_max_body_size 70m;`).

## Browser Extension

[Save to Anchor](https://github.com/korderos/anchor_webextension), a
community extension for Chrome, Edge, Brave and Firefox, saves the page
you're on, a selection or a link as a note, with tags, a colour and a pin,
and tells you when you've saved a page before. It works with Anchor+ as is:
in its settings, enter your server's address and the API token from
Settings › API token in the web app. If you set `CORS_ORIGINS`, allow the
extension access to your server when it asks. An end-to-end test
(`server/test/e2e/specs/browser-extension.e2e-spec.ts`) keeps the requests it
makes working.

## OIDC Authentication

Anchor supports OpenID Connect (OIDC) authentication for simplified credential management and streamlined multi-user deployments.

### Features

- Support for standard OIDC providers (Pocket ID, Authelia, Authentik, Keycloak, etc.)
- Configuration via environment variables or admin settings UI
- OIDC only mode: disable local username/password login
- Support for public OIDC clients (PKCE, no client secret required) and confidential ones, on the web and in the mobile app
- Auto create users on first login (if user signup is not disabled)
- Auto link existing users by email
- Connect an existing account from Settings, whatever its email
- Test the issuer URL from the admin settings before saving
- Several providers at once (say a home Pocket ID and a work Keycloak), each with its own sign-in button
- Optionally sign out of Anchor+ and the provider together, in both directions

### Pocket ID

To sign in with a [Pocket ID](https://pocket-id.org) you already run, whoever administers it adds an OIDC client for Anchor+ (**OIDC Clients → Add OIDC Client**) with:

- **Public Client** and **PKCE** ticked, so the phone app can sign in too
- Callback URLs `https://notes.example.com/api/auth/oidc/callback` and `anchor://oidc/callback`

**Admin → Sign-in → Single sign-on** in Anchor+ lists both URLs and can copy this request, ready to send. With the client ID they give back, either:

- fill in the issuer URL (your Pocket ID's address) and client ID there; **Test** checks Anchor+ can reach it, or
- put `ANCHOR_URL`, `POCKET_ID_URL` and `POCKET_ID_CLIENT_ID` in `.env` and start with [`docker-compose.pocket-id.yml`](docker-compose.pocket-id.yml) on top: `docker compose -f docker-compose.yml -f docker-compose.pocket-id.yml up -d`.

Anchor+ needs no secret or API key from Pocket ID. The first account to sign in becomes the admin. People who already have an account sign in as usual and use **Connect** under **Settings → Sign-in security** to link it to Pocket ID, even if the emails differ.

### Configuration

#### Mobile app

To sign in from the mobile app, add this redirect URI in your OIDC provider:

```
anchor://oidc/callback
```

Both public clients (PKCE, no client secret) and confidential clients work. The app opens the provider's sign-in page and hands the code it gets back to the server, which redeems it with the client's credentials, so a client secret never leaves the server. The app gets the provider's addresses from the server, so the sign-in page's address in the provider's discovery document must be reachable from the phone, not just from the server; plain `http://` addresses on your local network work too. When the provider turns a sign-in down, the app shows the provider's own reason.

App versions from before this needed a public client. To keep those working alongside a confidential client with a secret for the web, add a second, public client for the phone app with only the redirect URI above, and put its ID in **Phone app client ID** in the admin settings or in `OIDC_MOBILE_CLIENT_ID`. Both clients must be on the same issuer and give a person the same subject, so they stay one account.

With Logto, which gives each application one sign-in method, either use one **Native** application with both callback URLs and no secret, or a **Traditional Web** application for the web and a **Native** one for the phone. A Logto **SPA** application won't accept the phone's redirect URI.

#### Required Callback URL (Web)

When configuring your OIDC provider for web login, add this callback/redirect URL:

```
{APP_URL}/api/auth/oidc/callback
```

For example, if your Anchor instance is at `https://notes.example.com`, the callback URL would be:

```
https://notes.example.com/api/auth/oidc/callback
```

#### Environment Variables

Configure OIDC via environment variables in your `docker-compose.yml`. Pocket ID example:

```yaml
services:
  anchor-plus:
    image: ghcr.io/alxndrjhn/anchor-plus:latest
    environment:
      - OIDC_ENABLED=true
      - OIDC_PROVIDER_NAME=Pocket ID
      - OIDC_ISSUER_URL=https://pocketid.example.com
      - OIDC_CLIENT_ID=your-client-id
      - OIDC_CLIENT_SECRET=your-client-secret # Optional for public clients
      - OIDC_MOBILE_CLIENT_ID=your-phone-client-id # Optional, a separate public client for the phone app
      - DISABLE_INTERNAL_AUTH=false
      - OIDC_SYNC_SIGN_OUT=false # Optional, sign out of Anchor+ and the provider together
      - APP_URL=https://notes.example.com
```

#### Admin UI Configuration

Alternatively, configure OIDC via the admin panel (**Admin → Sign-in → Single sign-on**) when the three env vars are not all set.

#### Several providers

Anchor+ can offer more than one provider, for example a home Pocket ID next to a work Keycloak, or an old and a new provider while you move between them. The sign-in pages on the web and the phone show a **Continue with …** button for each one that's on.

The provider set up as above (with `OIDC_ISSUER_URL` and friends, or in the admin panel) is the first one. It keeps its callback URL, `{APP_URL}/api/auth/oidc/callback`, so an existing setup needs no change when you upgrade. Each further provider has an ID (lowercase letters, numbers and dashes) and its own callback URL:

```
{APP_URL}/api/auth/oidc/callback/<id>
```

plus `anchor://oidc/callback` for the phone app, as for the first one.

Add them in **Admin → Sign-in → Single sign-on → More providers**, which shows each one's callback URL, or with numbered environment variables, from 2 up:

| Variable | Required | Default | Description |
| --- | --- | --- | --- |
| `OIDC_<N>_ISSUER_URL` | Yes | — | Base URL of the provider |
| `OIDC_<N>_CLIENT_ID` | Yes | — | Client ID |
| `OIDC_<N>_CLIENT_SECRET` | No | — | Client secret. Omit for a public client (PKCE) |
| `OIDC_<N>_MOBILE_CLIENT_ID` | No | `OIDC_<N>_CLIENT_ID` | A separate public client for the phone app |
| `OIDC_<N>_PROVIDER_NAME` | No | `"OIDC Provider"` | Name on the sign-in button |
| `OIDC_<N>_ID` | No | `oidc-<N>` | The ID in its callback URL |
| `OIDC_<N>_ENABLED` | No | `true` | `false` hides it from the sign-in pages |
| `OIDC_<N>_SYNC_SIGN_OUT` | No | `false` | Sign out of Anchor+ and this provider together |

```yaml
    environment:
      # The first provider, as before
      - OIDC_ENABLED=true
      - OIDC_PROVIDER_NAME=Pocket ID
      - OIDC_ISSUER_URL=https://pocketid.example.com
      - OIDC_CLIENT_ID=your-client-id
      # A second one; its callback URL is https://notes.example.com/api/auth/oidc/callback/work
      - OIDC_2_ID=work
      - OIDC_2_PROVIDER_NAME=Work Keycloak
      - OIDC_2_ISSUER_URL=https://sso.example.org/realms/staff
      - OIDC_2_CLIENT_ID=anchor-plus
      - OIDC_2_CLIENT_SECRET=your-client-secret
```

Providers from the environment can't be changed in the admin panel, and win over one added there with the same ID. `DISABLE_INTERNAL_AUTH` (or **Only sign in with …**) applies whichever providers are on.

Accounts are linked to a provider by its issuer URL and the person's subject there, so one person can connect several providers to one account (**Settings → Sign-in security → Connect**), and the same subject at two providers stays two people. Signing in with a new provider whose verified email matches an account links it to that account, as with the first provider. Links made before Anchor+ supported several providers belong to the first one. Removing a provider keeps its links: add it back with the same issuer URL and its people sign in to their accounts again.

#### Signing out with the provider

By default, signing out of Anchor+ leaves you signed in at the provider, and signing out at the provider leaves your Anchor+ sessions alone. Each provider can be set to sign out together with Anchor+ instead: turn on **Sign out with …** in **Admin → Sign-in → Single sign-on** (in the provider's own settings under **More providers** for the others), or set `OIDC_SYNC_SIGN_OUT=true` (`OIDC_<N>_SYNC_SIGN_OUT=true` for numbered ones) when it's set up with environment variables. Then:

- Signing out of Anchor+, on the web or the phone app, also ends the session at the provider. The browser (or a browser sheet on the phone) briefly opens the provider's sign-out page, which sends you back to Anchor+'s sign-in page.
- When the provider ends a session, for example because you signed out there or an admin revoked it, it tells Anchor+ through back-channel logout, and the Anchor+ sessions that sign-in started end at once, on the web and on phones. This needs a provider that supports back-channel logout.

Only sessions started with that provider are affected: sessions started with a password, a passkey or another provider stay signed in, and so do sessions from before this version of Anchor+. Signing out of the provider from Anchor+ works for sessions started while the setting is on, since only then does Anchor+ keep the provider's ID token (which holds your name and email as the provider sent them) with the session, until it ends. Leave it off if your provider ends its sessions often, since every device signed in through it then signs out with them.

Register these with the provider:

| What | Value |
|------|-------|
| Post-logout redirect URIs | The provider's callback URL (`{APP_URL}/api/auth/oidc/callback`, or `…/callback/<id>` for the others) and `anchor://oidc/callback` |
| Back-channel logout URL | `{APP_URL}/api/auth/oidc/backchannel-logout` for the first provider, `{APP_URL}/api/auth/oidc/backchannel-logout/<id>` for the others |

The admin settings show the back-channel logout URL of each provider once the setting is on.

Notes for some providers:

- **Keycloak**: unless you fill in *Valid post logout redirect URIs*, Keycloak accepts the redirect URIs as post-logout ones too (`+` says the same explicitly). Put the back-channel URL in *Backchannel logout URL* and leave *Backchannel logout session required* on, so Keycloak names the session it ended.
- **Authentik**: add both post-logout URIs as redirect URIs of the *Logout* kind (Authentik 2026.5 or newer). The provider's invalidation flow needs a *User Logout* stage, such as `default-invalidation-flow`, or Authentik keeps its own session. For back-channel logout, set the *Logout URI* and pick *Back-channel* as the logout method. An Authentik provider without a signing key signs its logout tokens with the client secret, so Anchor+ needs the secret as well.
- **Zitadel**: add both URIs as *Post Logout URIs*; without them Zitadel refuses the sign-out. Set the back-channel logout URI on the application.
- **Pocket ID**: add both URIs as *Logout Callback URLs*. Pocket ID calls the back-channel URL when access is revoked, not on a plain sign-out.
- **Microsoft Entra ID**: reuses the sign-in redirect URIs for signing out, and has no back-channel logout.
- **Authelia, Kanidm, Google, tsidp**: have no sign-out support that Anchor+ can use; leave the setting off.

On an iPhone, signing out asks for the same permission to open the provider as signing in does, because its page opens in a secure browser sheet. If the provider doesn't send you back, close the sheet: Anchor+ has already signed out.

#### OIDC Providers with a Private CA

If your OIDC provider's TLS certificate is signed by a private CA, the Anchor server may fail to connect with `unable to get local issuer certificate`. Mount the CA's public certificate (PEM format, not its private key) read-only and set `NODE_EXTRA_CA_CERTS` to its absolute path inside the container.

Save the certificate as `./certs/oidc-ca.crt` relative to your Compose file, then merge these entries into the existing `anchor` service. Keep your other environment variables, volumes, and the top-level `volumes` declaration:

```yaml
services:
  anchor:
    environment:
      - NODE_EXTRA_CA_CERTS=/usr/local/share/ca-certificates/oidc-ca.crt
    volumes:
      - anchor_data:/data
      - ./certs/oidc-ca.crt:/usr/local/share/ca-certificates/oidc-ca.crt:ro
```

Node reads `NODE_EXTRA_CA_CERTS` only at process startup. Recreate the container after changing the configuration:

```bash
docker compose up -d --force-recreate anchor
```

This configures server-side certificate trust only. The native mobile app and your browser must trust the OIDC provider's CA separately.

## Keyboard Shortcuts (Web)

Modelled on Google Keep. Single keys work when no text field has focus.

| Where | Key | Action |
|---|---|---|
| Note lists | `C` | New note |
| | `L` | New checklist |
| | `/` or `Ctrl/⌘ K` | Search |
| | `Ctrl/⌘ A` | Select all notes |
| Open note | `E` | Archive / unarchive |
| | `#` | Move to trash |
| | `F` | Pin / unpin |
| | `Esc` | Close the note (in a text field, the first `Esc` leaves the field) |
| | `Ctrl/⌘ Enter` | Close the note, from anywhere |
| In the text | `Ctrl/⌘ Shift 8` | Checklist on / off |
| | `Ctrl/⌘ ]` / `Ctrl/⌘ [` | Indent / outdent list item |
| | `Ctrl/⌘ Shift L` / `E` / `R` / `J` | Align left / centre / right / justify |
| | `Tab` in the title | Jump to the note text |

## Backup and Restore

To back up the whole server (all accounts) and move it to another, see
[Backing Up the Server](#backing-up-the-server). To export your own notes:

Log into your Anchor deployment, go to **Settings**, scroll to **Export & Import** and export **Anchor backup (.zip)**.

The resulting `anchor-export-YYYY-MM-DD.zip` contains:

- `manifest.json` which includes the backup metadata, tags, notes, and attachment references in plain text
- the referenced attachments, stored within the `attachments` folder structure

Restore the notes by uploading that file through the web UI. Go to **Settings**, then scroll down to the **Export & Import** section.

## Troubleshooting & Collecting Logs

Anchor never collects any data. When you need to report a bug, you can collect logs yourself and share them with the maintainer.

**Mobile app**

1. Reproduce the issue.
2. Open Settings → View Logs.
3. Tap the **Export** button at the bottom, then share the saved `.log` file in your bug report.

> Sensitive values are stripped before anything is written to the log file. This includes authorization headers, passwords, tokens, refresh tokens, secrets, and email addresses, which are always replaced with `***`.

Logs are stored locally on the device only (rolling, ~2 MB max).

## Roadmap

Future planned features:

- Real-time collaboration

## Tech Stack

- **Backend**: Nest.js, PostgreSQL, Prisma
- **Mobile**: Flutter
- **Web**: Next.js, TypeScript

## Security

Found a vulnerability? Please report it privately, not in a public issue:
see [SECURITY.md](SECURITY.md).

## Contributing

1. Fork the repository
2. Create a feature branch:
   ```bash
   git checkout -b feature/your-feature
   ```
3. Make your changes
4. Ensure builds pass and code is linted:
   - Web: `cd web && pnpm build && pnpm check`
   - Server: `cd server && pnpm build && pnpm check`
5. Commit changes:
   ```bash
   git commit -m "Describe your change"
   ```
6. Push and create a Pull Request

### Code style

Linting and formatting are enforced in CI and by a pre-commit hook
(`.githooks/pre-commit`) that checks staged files.
Running `pnpm install` in either `web` or `server`
enables the hook automatically (via the `prepare` script). To enable it manually:

```bash
git config core.hooksPath .githooks
```

Before committing, fix issues with `pnpm check:fix` in the relevant project.

### Design tokens

The web app's colors, text sizes, spacing, corners, shadows and motion live in
`design/tokens/` (W3C Design Tokens format). `web/app/styles/tokens.css`,
`web/app/styles/notes.css` and `web/lib/design/tokens.ts` are built from them,
so change the tokens rather than those files. After changing a token, run this
from the repository root (it reads icons from `web/node_modules`, so run
`pnpm install` in `web` first):

```bash
node design/build/build.mjs
```

CI runs it with `--check` and fails if the built files are out of date.

### Translations

Anchor+ speaks English, German (`de`), Polish (`pl`) and Danish (`da`); the phone
app also speaks Simplified and Traditional Chinese (`zh`, `zh-Hant`). English is
the source text; the other languages are translations of it. Native speakers are
very welcome to fix wording: the German and Polish texts were machine-made and
still need a careful read.

- **Web app (and the desktop app, which shows it):** `web/messages/<language>/`,
  one JSON file per part of the app (`notes.json`, `settings.json`, …). Messages
  use ICU syntax: `{name}` placeholders, `{count, plural, one {# note} other {# notes}}`,
  and tags like `<b>…</b>`.
- **Phone app:** `mobile/lib/l10n/app_<language>.arb`. The `@key` entries in
  `app_en.arb` say where each message shows.

To fix a translation, edit the value and keep the key, the `{placeholders}`, the
plural and select options' arguments and the tags as they are (a language may
add plural forms, such as Polish `few` and `many`, but always keeps `other`).

To add a language, for example French (`fr`):

1. Web: copy `web/messages/en` to `web/messages/fr`, translate the values, add
   `"fr"` to `LOCALES` in `web/lib/i18n/locales.ts`, its date-fns locale in
   `web/lib/i18n/date-locale.ts`, its name in `common.language` in every
   language, then run `node scripts/messages-index.mjs` in `web` and wire it into
   `loadMessages` in `web/lib/i18n/messages.ts`.
2. Phone: add `mobile/lib/l10n/app_fr.arb` with `"@@locale": "fr"` and every
   message of `app_en.arb` (no `@key` entries needed), add it to `appLanguageNames`
   in `mobile/lib/features/settings/presentation/language_controller.dart`,
   `CFBundleLocalizations` in `mobile/ios/Runner/Info.plist` and
   `mobile/android/app/src/main/res/xml/locales_config.xml`, then run
   `dart run tool/native_strings.dart` in `mobile`. That writes the strings
   that live outside Flutter (the iPhone share extension and permission prompts,
   and Android's widget, shortcuts and notifications) from the ARB files.

Tests check that every language has the same keys, placeholders and plurals as
English: `pnpm test messages` in `web` and `flutter test test/l10n_test.dart` in
`mobile`.

## License

This project is licensed under the GNU Affero General Public License v3.0 (AGPL v3) - see the [LICENSE](LICENSE) file for details.

Anchor+ is a modified version of [Anchor](https://github.com/ZhFahim/anchor) by
ZhFahim and its contributors, also AGPL v3, and has been developed separately
from it since November 2026.

## Big Thanks to

Anchor+ builds on work these people shared first. Commits that carry their
work start with "(thanks to …)", so `git log --grep "thanks to"` finds them.

- **[ZhFahim](https://github.com/ZhFahim)** (Zahidul Hoque Fahim), who created
  Anchor: the apps, the redesign, the icon, account deletion, home screen
  widgets, the platform text menus, translations support and much more.
  [Buy them a coffee](https://www.buymeacoffee.com/zahid)
- **[GitGitro](https://github.com/GitGitro)**: extra headers for an access
  proxy in front of the server. [Buy them a coffee](https://buymeacoffee.com/gitro)
- **[bl4ckh4nd](https://github.com/bl4ckh4nd)**: the Columns layout, the
  ideas behind encrypted authenticator keys and signing out other devices, and
  asking for the authenticator code on OIDC sign-ins too.
- **[assuse](https://github.com/assuse)**: the Simplified and Traditional
  Chinese translations.
- **[monsterlag](https://github.com/monsterlag)**: the guide to OIDC providers
  with a private CA.
- **[dylanlangston](https://github.com/dylanlangston)**: the more robust phone
  sign-in with OIDC providers (plain-http addresses, client secrets kept on the
  server).
- **[SirBogner](https://github.com/SirBogner)**: the Danish translation.
- **[gedeade](https://github.com/gedeade)**: the shorter Polish labels for the
  note fonts and the log level filter.

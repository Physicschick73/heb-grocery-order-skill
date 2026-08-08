# One-time setup: HEB grocery automation

## 1. Install the skill in Grok

Copy this folder into your Grok skills directory:

```bash
mkdir -p ~/.grok/skills
cp -R /path/to/heb-grocery-order-skill ~/.grok/skills/heb-grocery-order
# Or clone:
# git clone https://github.com/<OWNER>/heb-grocery-order-skill.git ~/.grok/skills/heb-grocery-order
```

Grok should pick up `/heb-grocery-order` within a few seconds (skills auto-reload).

## 2. Apple Reminders access

1. Keep a list named **Groceries** (or pass `--list "Your List"` / edit the skill).
2. If scripts fail with permission errors:
   - **System Settings → Privacy & Security → Automation** — allow Terminal / Grok to control **Reminders**
   - **System Settings → Privacy & Security → Reminders** — allow the same apps if listed
3. Smoke test:

```bash
bash ~/.grok/skills/heb-grocery-order/scripts/read_groceries.sh
```

## 3. TinyFish (required for real HEB cart loading)

HEB requires a **logged-in** session. Never put your password in chat.

1. Install/connect the **TinyFish** plugin in Grok and complete OAuth (`/mcps` → tinyfish → sign in).
2. Create a **Browser Context Profile** named e.g. `HEB`:
   - TinyFish dashboard → Browser Context Profiles → create profile
   - Setup browser → open [heb.com](https://www.heb.com) → **sign in** → save  
   **or** import cookies from Chrome after you’re already logged in (see TinyFish CLI `profile import-cookies`).
3. Note your **profile_id** (looks like `prof_…`). Put it only in **your** local skill config or tell Grok once — do not commit it to a public fork.

Runs use:

- `use_profile: true`
- `profile_id: "<your-id>"`

Optional: connect TinyFish **Vault** so a stale session can re-login without pasting secrets.

### If HEB says “too many login attempts”

Stop retrying. Sign in **once** in normal Chrome, wait for the rate limit to clear, then refresh the Browser Context Profile (setup browser save or cookie import). Prefer cookie import over hammering login in automation.

### Chrome “Profile 1” vs “Default”

Stock `tinyfish profile import-cookies` looks for Chrome’s **Default** profile. If you use another Chrome profile, import cookies with a helper that points at that profile, or sign in via TinyFish’s setup browser instead.

## 4. Item aliases (optional but high value)

Edit:

`~/.grok/skills/heb-grocery-order/references/item-aliases.json`

Map reminder wording → HEB search / preferred package sizes (coffee bag size, cheese package size, exact deli SKUs, etc.).

## 5. First live run (safe)

1. Say: **`/heb-grocery-order`** or “load my groceries into HEB”.
2. Review the Reminders dump.
3. Allow add-to-cart only.
4. You pick a curbside slot and checkout in the HEB UI **or** say **checkout** only after the summary looks right.

## 6. Shared list with spouse / household

Whoever adds incomplete items to **Groceries** is the source of truth. Completing items after a successful cart add keeps the shared list clean for everyone.

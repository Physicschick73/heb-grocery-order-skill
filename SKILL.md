---
name: heb-grocery-order
description: >
  Build an H-E-B web cart from a shared Apple Reminders "Groceries" list,
  matching items against H-E-B past purchases / search, then stop for review
  before checkout. Marks successfully carted items complete in Reminders.
  Triggers: /heb-grocery-order, /heb-order, /groceries, "order groceries",
  "H-E-B cart", "load grocery list", "HEB from reminders", "grocery order from list".
metadata:
  short-description: "Reminders → H-E-B cart (review before checkout)"
---

# H-E-B Grocery Order from Reminders

Load the shared **Apple Reminders → Groceries** list into an **H-E-B.com** cart using past purchases when possible. **Never place the order** unless the user explicitly says to checkout after reviewing the cart summary.

Designed for Texas households that shop H‑E‑B and keep a shared Reminders list.

## Safety (non-negotiable)

- **Add to cart only** by default. Do **not** click Place Order / Checkout / Submit Payment unless the user explicitly says e.g. **"checkout"** or **"place the order"** *after* seeing the cart summary.
- Never put HEB passwords, 2FA codes, or payment details in a TinyFish `goal`. Use a **Browser Context Profile** (preferred) and/or **Vault**.
- Prefer the account’s usual store / fulfillment. Do not change store, payment, or addresses unless the user asks.
- If TinyFish is not authenticated or no HEB profile exists, **stop and guide setup** — do not improvise login with typed credentials.

## When to run

User wants groceries ordered or cart-loaded from their **Groceries** reminders (often shared with household), via HEB web.

---

## Prerequisites (one-time; check each run)

| Need | How |
|------|-----|
| **Reminders access** | macOS Automation permission so `osascript` can read Reminders. Script: `scripts/read_groceries.sh` |
| **TinyFish MCP** | Connected in Grok (plugin + OAuth). If unavailable, export the list and open HEB for the user manually. |
| **HEB Browser Context Profile** | Create a TinyFish profile (e.g. name `HEB`), sign in to [heb.com](https://www.heb.com) once (or import Chrome cookies), then pass `use_profile: true` and that profile’s `profile_id`. **Do not hardcode someone else’s profile id.** |
| **Optional aliases** | `references/item-aliases.json` maps reminder phrases → better HEB search terms / preferred sizes |

If prerequisites fail, report what’s missing and give setup steps — do not invent a cart.

See `references/setup.md` for a full first-time walkthrough.

---

## Workflow

### Step 1 — Read the Groceries list

```bash
bash <SKILL_DIR>/scripts/read_groceries.sh
# or, after install under ~/.grok/skills/heb-grocery-order:
bash ~/.grok/skills/heb-grocery-order/scripts/read_groceries.sh
```

Optional:

```bash
bash ~/.grok/skills/heb-grocery-order/scripts/read_groceries.sh --json
bash ~/.grok/skills/heb-grocery-order/scripts/read_groceries.sh --list "Groceries"
```

Show the user a short bullet list of incomplete items. If empty: stop.

### Step 2 — Normalize items (local)

For each incomplete reminder:

1. Strip quantity prefixes if present (`2x milk` → qty 2, item milk; `milk x2`).
2. Apply `references/item-aliases.json` when the reminder name (case-insensitive) matches a key.
3. Keep an array of `{ reminder, search_term, qty, note }`.

Default qty = **1** unless parsed or noted.

### Step 3 — Authenticated HEB automation (TinyFish)

Use TinyFish `run_web_automation` (discover schema with `search_tool` first).

- `url`: `https://www.heb.com`
- `use_profile`: `true`
- `profile_id`: the user’s own HEB profile id
- `browser_profile`: prefer `stealth` if HEB blocks automation
- `proxy_config`: US often helps for HEB
- Cap `agent_config.max_steps` (e.g. 80–150 depending on list length)

#### Goal template (customize per run)

```
You are shopping on H-E-B for a logged-in household.

OBJECTIVE: For each grocery item below, find the best match and ADD IT TO THE CART.
Prefer products the account has purchased before (Buy again / Past purchases / previously bought badges).

ITEMS (in order):
1. <search_term> — qty <n> — reminder: "<raw>" — notes: "<note or none>"
2. ...

FOR EACH ITEM:
1. Search using the search_term.
2. Prefer exact brand/type matches; past-purchased variants; common household sizes.
3. Apply any size defaults from the user's aliases (e.g. preferred package sizes).
4. Set quantity as requested.
5. Add to cart.
6. Record: reminder, product name, size, price, qty, status (added | not_found | ambiguous | out_of_stock).

IF AMBIGUOUS without past-purchase signal: skip and list top 2 options (do not add).
IF NOT FOUND / OUT OF STOCK: skip and continue.

FULFILLMENT: Keep the account default store. Do not change delivery address or payment.

HARD STOPS — NEVER:
- Place order, checkout, submit payment, or confirm purchase
- Remove unrelated existing cart items unless the user asked to clear the cart
- Change account email, password, payment cards, or addresses

WHEN DONE: Open the cart and capture full cart lines + estimated total.
```

#### Structured output

```json
{
  "type": "object",
  "properties": {
    "store": { "type": "string" },
    "fulfillment": { "type": "string" },
    "items": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "reminder": { "type": "string" },
          "status": { "type": "string" },
          "product_name": { "type": "string" },
          "size": { "type": "string" },
          "qty": { "type": "number" },
          "price": { "type": "string" },
          "notes": { "type": "string" }
        }
      }
    },
    "cart_total_estimate": { "type": "string" },
    "blockers": { "type": "array", "items": { "type": "string" } }
  }
}
```

### Step 4 — Report and wait

Present a clear summary of added / skipped / ambiguous items, store, and cart total.

### Step 4b — Mark successfully added items complete in Reminders (**default**)

For every item with `status: added`:

```bash
bash ~/.grok/skills/heb-grocery-order/scripts/complete_groceries.sh \
  "Exact reminder name 1" "Exact reminder name 2"
```

- Complete **only** successfully carted items (exact name match).
- Do **not** complete not_found / ambiguous / out_of_stock.
- User can opt out: “don’t check off reminders”.

### Step 5 — Optional checkout (explicit only)

Only if the user clearly requests checkout **after** reviewing the cart:

1. Confirm store, fulfillment slot if required, payment method on file (never display full card numbers).
2. Complete checkout via TinyFish; capture order number.
3. Never change payment method without asking.

---

## Modes

| User intent | Behavior |
|-------------|----------|
| Default / “load cart” | Steps 1–4b (cart + complete reminders; no checkout) |
| “What do we need?” | Step 1 only |
| “Checkout” | Step 5 after cart exists |
| “Dry run” | Match only; do not add to cart |
| “Clear cart first” | Empty HEB cart before adding |

---

## If TinyFish is unavailable

1. Still run `read_groceries.sh` and show the list.
2. Open `https://www.heb.com` for the user.
3. Provide a checklist and suggest HEB **Buy again**.

---

## Alias file

Path: `references/item-aliases.json`

Map how your household writes reminders → HEB search / preferred SKUs. Examples only — edit for your kitchen.

---

## Do not

- Place an HEB order without explicit post-review approval
- Put credentials in goals
- Complete Reminders for items that were **not** successfully added
- Share or hardcode another user’s `profile_id`, API keys, or cookies

---

## Related files

| Path | Role |
|------|------|
| `scripts/read_groceries.sh` | Export incomplete Groceries reminders |
| `scripts/complete_groceries.sh` | Mark items complete after successful cart add |
| `references/heb-urls.md` | HEB matching tips |
| `references/item-aliases.json` | Reminder → search term map (personalize) |
| `references/setup.md` | One-time TinyFish + Reminders setup |

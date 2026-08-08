# H‑E‑B grocery order skill (Grok)

**Apple Reminders → H‑E‑B cart** for Texas households — built for [Grok Build](https://x.ai) + [TinyFish](https://www.tinyfish.ai) browser automation.

Keep a shared **Groceries** list on your iPhone/Mac (you + spouse). When it’s time to order, tell Grok:

```text
/heb-grocery-order
```

Grok reads incomplete reminders, matches them to H‑E‑B (preferring **Buy it again** / past purchases), **adds to cart**, marks carted items complete in Reminders, and **stops for your review**. Checkout only if you explicitly ask.

> **Not affiliated with H‑E‑B.** Use at your own risk. You are responsible for your H‑E‑B account, payment methods, and any orders placed.

## Why Texans might care

- Shared family grocery list already lives in **Reminders**
- H‑E‑B is where you shop; **Buy it again** gets the right brands/sizes
- No more retyping the list into the website
- Human checkpoint before money moves

## Requirements

| Piece | Notes |
|--------|--------|
| **macOS** | Scripts talk to Apple Reminders via AppleScript |
| **[Grok Build](https://docs.x.ai)** | Skill host |
| **TinyFish** | Logged-in HEB browser automation (OAuth + Browser Context Profile) |
| **H‑E‑B account** | Curbside / delivery / in-store as you prefer |

## Install

```bash
git clone https://github.com/OWNER/heb-grocery-order-skill.git ~/.grok/skills/heb-grocery-order
```

Replace `OWNER` with this repo’s GitHub owner after publish.

Or copy the folder:

```bash
cp -R heb-grocery-order-skill ~/.grok/skills/heb-grocery-order
```

Then open Grok and run `/heb-grocery-order` (or see `references/setup.md`).

## Day-to-day

1. Add items to shared Reminders list **Groceries**
2. In Grok: `/heb-grocery-order` or “load my groceries into HEB”
3. Review cart summary
4. Tweak if needed, then checkout yourself or say **checkout**

## Privacy

This public template intentionally **excludes**:

- TinyFish API keys and OAuth tokens  
- Browser cookies / session dumps  
- Personal `profile_id` values  
- Your real store, name, email, or household product history  

After install, configure **your** TinyFish HEB profile and edit `references/item-aliases.json` for your kitchen. **Never commit** keys or cookies to a public fork.

## Safety defaults

- Cart only unless you say checkout  
- No passwords in automation goals  
- Completes Reminders only for items **successfully** added to cart  

## Layout

```text
heb-grocery-order-skill/
├── SKILL.md                 # Agent instructions (Grok skill)
├── README.md
├── LICENSE
├── scripts/
│   ├── read_groceries.sh    # Export incomplete reminders
│   └── complete_groceries.sh
└── references/
    ├── setup.md             # First-time setup
    ├── heb-urls.md          # HEB matching tips
    └── item-aliases.json    # Example aliases (edit me)
```

## Optional: preferred package sizes

Put your defaults in `item-aliases.json`, for example:

```json
{
  "Houston blend coffee beans": "Houston Blend whole bean coffee 2 lb",
  "Shredded sharp cheddar cheese": "H-E-B Sharp Cheddar Shredded Cheese 32 oz"
}
```

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Reminders permission / hang | Grant Automation + Reminders access; large completed history can make AppleScript slow |
| HEB login rate limit | Sign in once in Chrome; refresh TinyFish profile; don’t hammer login |
| Automation blocked | TinyFish `stealth` + US proxy; refresh cookies |
| Wrong product | Add a better alias; prefer past-purchase matches |

## Credits

Workflow designed for Grok Build skills + TinyFish Web Agent. Inspired by real Texas H‑E‑B curbside routines.

## License

MIT — see [LICENSE](LICENSE).

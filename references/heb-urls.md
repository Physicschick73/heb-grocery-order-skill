# H-E-B web paths (agent reference)

UI changes often; treat these as starting points, not hard requirements.

| Purpose | URL / place |
|---------|-------------|
| Home / search | `https://www.heb.com` |
| Cart | Usually cart icon → `/cart` or similar after login |
| Past purchases / Buy again | Account menu or “Buy it again” / order history once signed in |
| Shopping lists | Account → lists (if household uses HEB lists too) |

## Matching strategy (order of preference)

1. **Buy it again / previously purchased** match for the search term  
2. Exact product title match from search results  
3. Same brand + size as typical household purchase  
4. Generic store brand only when the reminder is generic (“Milk”, “Sugar”)  
5. Skip + report if still ambiguous  

## Fulfillment notes

- Curbside / delivery / in-store pickup may require a **time slot** only at checkout — cart loading usually works without a slot.
- Store selection: keep the account default; only change if the site blocks shopping until a store is chosen.
- Alcohol, age-restricted, or “see associate” items may need manual handling — flag them.

## Anti-bot

If search never loads or the run returns empty:

- Prefer TinyFish `browser_profile: stealth`
- Refresh the HEB Browser Context Profile (re-login + save)
- Avoid rapid repeated full-cart runs the same hour

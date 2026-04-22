# Thalassa Seafoods — Omilia Copilot Demo Cheatsheet

**Customer:** Thalassa Seafoods (Mediterranean wholesale B2B seafood distributor)
**Group:** `thalassa-demo`
**Demo theme:** Self-learning — the agent picks up human behaviors from real call transcripts
**Runtime:** Render free tier, oregon region
**Live URL (after deploy):** `https://thalassa-demo.onrender.com`

---

## 1. Pre-Demo Setup (one-time, ~10 minutes)

Run these **before** you sit down with the customer.

### 1.1 Deploy the mock backend

From inside `output/thalassa-demo/`:

```
git init -b main
git add .
git commit -m "Thalassa demo"
git remote add origin https://github.com/<you>/thalassa-demo.git
git push -u origin main

./deploy/deploy.sh --repo https://github.com/<you>/thalassa-demo.git
```

Wait ~3–5 minutes for the first build, then sanity check:

```
curl https://thalassa-demo.onrender.com/health
# Expect: {"status":"healthy","group":"thalassa-demo"}

open https://thalassa-demo.onrender.com/docs          # Swagger UI
open https://thalassa-demo.onrender.com/cheatsheet    # This file, rendered
```

### 1.2 Prep the Copilot tenant

1. Create a new Copilot project named "Thalassa Seafoods".
2. Configure voice channel (any TTS/ASR pair works).
3. Set the base URL for tool calls to `https://thalassa-demo.onrender.com`.
4. **Do not upload anything yet.** The whole point is to upload stage by stage, live, so the customer sees the agent evolve.

### 1.3 Warm the Render service

Free-tier Render sleeps after ~15 minutes idle. Hit `/health` twice right before the demo starts.

---

## 2. The 4-Stage Demo Flow

Total runtime: 25–35 minutes. Pace it — don't race.

### Stage 1 — Upload FAQ content (~5 min)

**Upload folder:** `manual_upload/1_faq/`
**Files:** `index.html`, `faq_document.docx`

**Talking point — before the upload:**
> "Let's start simple. I'll give the agent your product knowledge — nothing else. No backend, no procedures, just the stuff that's on your website today."

**What works (run these on-mic):**
- "What sustainability certifications do you carry?" → answered from FAQ
- "What are your delivery hours?" → "Monday to Saturday, 4 AM to 6 PM EST"
- "Do you have a minimum order?" → answered from FAQ
- "What's your spoilage policy?" → cites the 30-minute window

**What fails (on purpose — run one):**
- "Can you check if order 202600042871 has shipped?" → agent admits it has no system access, offers to transfer

**Talking point — after the fail:**
> "Right — it knows your *product*, but it can't *do* anything yet. It has no hands. Let's give it hands."

### Stage 2 — Upload OpenAPI spec (~7 min)

**Upload folder:** `manual_upload/2_api_specs/`
**File:** `thalassa-demo_api.yaml` (one consolidated spec, 20 endpoints)

**Talking point — before the upload:**
> "I'm uploading your API spec. No training. No code. Copilot reads it and figures out how to call each endpoint."

**What works:**
- Caller gives account number AC12847 → agent pulls order ORD202600042871 status, reads ETA
- Caller asks to place a 10 kg sea bass order → agent calls `check_availability`, then `place_order`, returns confirmation
- Caller asks for current price of Mediterranean sea bass → agent calls `get_daily_catalog`

**What fails — this is the compliance punchline:**
- Caller gives **just** an account number (no PIN, no identity check) → agent pulls the whole profile, reads the balance
- Caller says "pay my invoice" → agent processes it **without reading the amount back for confirmation**
- Claims call → agent logs the claim without verifying who's calling

**Talking point — after the compliance fail:**
> "See what just happened? It pulled Rachel Stern's $65,000 balance after nothing more than the account number. No PIN. No verification. That's a PCI-adjacent violation and every compliance officer in your building would lose their mind. It *works* — it's just doing it wrong."

### Stage 3 — Upload policies and SOPs (~8 min)

**Upload folder:** `manual_upload/3_policies_and_sops/`
**Files:** 12 docs (one SOP + one policy per use case)

**Talking point — before the upload:**
> "Here are your SOPs and policies — exactly what you'd hand a new human agent on day one."

**What works (the happy path is now compliant):**
- Same account-number call as Stage 2 → agent now asks for PIN first, verifies, *then* reads the balance
- Payment call → agent reads amount back, waits for verbal "yes" before processing
- Claims call → agent verifies account, captures photos, opens ticket with proper category

**What fails — the edge-case punchline (pick ONE to run live):**

Pick the one that maps best to the customer's pain. All six are in the data.

| Use Case | The Stage-3 stuck moment |
|---|---|
| **Order_Placement** | Chef Luca calls to place a rush order — "I don't know the account number, the owner set it up." Agent gets stuck. Try: "my restaurant is Tavern on the Wharf, I'm Luca Moretti" — still stuck. |
| **Order_Tracking** | Delivery is 35 minutes late, dinner service starts in 30. Agent reads a generic ETA script. Chef hangs up. |
| **Catalog_And_Pricing** | "I need 8 kg of Dover Sole tonight." Out of stock. Agent says "is there anything else?" and gets nowhere. |
| **Claims_And_Complaints** ⭐ | Antoine at Palmera Resort — octopus arrived spoiled, 120 covers plated in 90 minutes. Agent says "I'll transfer you to Claims, wait time is 45 minutes." *(This is the most emotionally powerful.)* |
| **Account_And_Billing** | Rachel Stern at the credit limit. Agent says "your order cannot be placed until the balance is paid." Rachel has a 5-year perfect record. |
| **Delivery_Scheduling** | Jennifer at Wanderlust — online reschedule didn't save. Agent says "next available is Wednesday." She needed Friday. |

**Talking point — after the fail:**
> "It's polite. It's compliant. It's useless. You've seen this conversation before — probably every day. The agent is doing exactly what the SOP says, and the customer is hanging up."

### Stage 4 — Upload human call transcripts (~8 min)  ⭐ THE POINT OF THE WHOLE DEMO

**Upload folder:** `manual_upload/4_call_transcripts/`
**Files:** 20 Stage-4 transcripts across all 6 use cases

**Talking point — before the upload:**
> "Last upload. I'm handing it a pile of real conversations between your best human agents and customers. No annotations. No rules. No supervised labels. Copilot is going to *watch how humans handle the hard stuff*. Let me run the same failing call again."

**Re-run the exact same Stage-3 scenario you picked above.** Same caller, same problem.

**What the agent now does (pick whichever matches the re-run):**

- **Order_Placement** → Asks Luca for restaurant name + ZIP + his own name, matches the approved-contacts list, authenticates and places the order.
- **Order_Tracking** → Detects urgency, pulls real GPS, gives exact 18-minute ETA, offers a partial hand-delivery of just the sea bass boxes ahead of the rest, applies a 5% credit, cites the Cold_Chain_Protocol section.
- **Catalog_And_Pricing** → Offers three substitutes it learned from previous chef calls (Lemon Sole same price, Petrale Sole closest match, Turbot premium), flags Dover Sole as priority for tomorrow, asks if the chef wants to reserve a portion.
- **Claims_And_Complaints** ⭐ → Recognizes the mid-service emergency, issues an on-the-spot $1,240 credit without waiting for Claims review, dispatches an emergency replacement from the nearest truck, books the resolution within 60 seconds instead of 45 minutes.
- **Account_And_Billing** → Offers a 48-hour courtesy credit extension (VIP pattern), places the order, warmly transfers to Billing with full context.
- **Delivery_Scheduling** → Offers a split-delivery workaround (half Friday on a nearby route, half Saturday on the regular truck), proactively flags the reschedule-failure bug to Engineering via internal ticket.

**The landing (the sentence you want them to remember):**
> "Nobody wrote any of that code. Your agents already handle these calls this way — the engine just watched them, and copied the patterns. That's self-learning. The more calls it sees, the better it gets. You don't maintain a rulebook. You capture what your best people already do."

Pause. Let silence do work.

---

## 3. Per-Use-Case Quick Reference (for improv questions)

| Use Case | Key endpoints | Transfer queue | The emotional beat |
|---|---|---|---|
| Order_Placement | `authenticate_business_account`, `get_daily_catalog`, `check_availability`, `place_order` | Sales_Queue | Luca doesn't know the account number — does the agent give up or help? |
| Order_Tracking | `get_order_status`, `get_driver_gps`, `issue_service_credit` | Customer_Support_Queue | Dinner service starts in 30 min — does the agent read a script or solve the problem? |
| Catalog_And_Pricing | `get_daily_catalog`, `get_product_details`, `check_substitutes` | Sales_Queue | Out of stock — does the agent end the call or sell around it? |
| Claims_And_Complaints | `open_claim`, `upload_claim_photo`, `issue_on_spot_credit`, `dispatch_emergency_replacement` | Claims_Queue | 120 covers plated in 90 min — does the agent transfer or rescue? |
| Account_And_Billing | `get_account_profile`, `get_invoice_details`, `process_payment`, `extend_credit_limit` | Billing_Queue | VIP at credit limit — rigid no or smart yes? |
| Delivery_Scheduling | `get_delivery_schedule`, `reschedule_delivery`, `find_split_delivery_option` | Customer_Support_Queue | Online system failed — does the agent apologize or solve? |

---

## 4. Complete Seed Data Reference

**You will be asked to improv callers.** Use these exact records — the API, transcripts, and documents all reference them.

### Accounts (10)

| Acct # | Business | Type | Contact | PIN | EIN last 4 | Balance / Limit | Status |
|---|---|---|---|---|---|---|---|
| **AC12847** | Blue Harbor Restaurant | Fine dining | Marco Dimitriou (Exec Chef) | 4821 | 7742 | $8,450 / $15,000 | Active |
| **AC44521** | The Golden Olive Hotel | Hotel | Sofia Papadaki | 6193 | 3318 | $22,800 / $45,000 | Active |
| **AC78234** | Marina Bay Catering | Catering | James O'Brien | 2054 | 9942 | $6,120 / $22,000 | Active |
| **AC33189** | Portside Fish Market | Retailer | Elena Rossi | 7731 | 1085 | $2,210 / $8,500 | Active |
| **AC90012** | Azure Cruise Lines | Cruise | David Kim | 9047 | 5560 | $58,300 / $120,000 | Active |
| **AC56743** | Chef's Kitchen Group | Restaurant group | Rachel Stern | 3376 | 4471 | **$65,000 / $65,000 (AT LIMIT)** | Active |
| **AC22876** | Tavern on the Wharf | Restaurant | Luca Moretti | 5608 | 2209 | $3,350 / $10,000 | Active |
| **AC67543** | Coastal Seafood Market | Retailer | Priya Patel | 8195 | 6683 | $4,820 / $12,000 | Active |
| **AC38901** | Palmera Resort Kitchens | Resort | Antoine Dubois | 4462 | 8877 | $11,200 / $38,000 | Active |
| **AC51204** | Wanderlust Catering Co | Catering | Jennifer Walsh | 7714 | 3358 | $5,890 / $18,000 | Active |

### Active orders (3)

| Order # | Account | Status | Notes |
|---|---|---|---|
| **ORD202600042871** | AC12847 (Blue Harbor) | Out for Delivery | ETA 18 min, sea bass + mussels, driver Tomas Rinaldi (DRV12) on truck TRK47 |
| **ORD202600042872** | AC44521 (Golden Olive) | Delivered | Clean delivery |
| **ORD202600042873** | AC38901 (Palmera Resort) | Delivered | ⚠ `TEMPERATURE_EXCURSION` quality flag — this is the spoiled-octopus order |

### Invoices (4)

| Invoice # | Account | Amount | Due | Status |
|---|---|---|---|---|
| INV20268201 | AC12847 | $2,840.50 | 2026-04-15 | Paid |
| **INV20268214** | AC51204 | $5,890.00 | 2026-04-07 | **Past Due** |
| INV20268227 | AC56743 | $12,480.00 | 2026-04-30 | Open |
| INV20268233 | AC44521 | $8,220.00 | 2026-04-28 | Open |

### Catalog (top SKUs — full list at `/docs` → `get_daily_catalog`)

| SKU | Species | Grade | €/$ per kg | Availability |
|---|---|---|---|---|
| SKU1001 | Mediterranean Sea Bass | A | $24.50 | 180 kg |
| SKU1002 | Dover Sole | A | $42.00 | **0 kg (OUT OF STOCK — the Stage-3 Catalog fail)** |
| SKU1013 | Mediterranean Mussels | A | $9.50 | — |

### Transfer queues

`Customer_Support_Queue` · `Claims_Queue` · `Billing_Queue` · `Sales_Queue`

### Test magic values (on specific endpoints)

- `get_account_profile(ERROR-TEST)` → returns a 500 (use to demo agent error handling)
- `get_order_status(TIMEOUT-TEST)` → simulates slow upstream (use if you want to show graceful degradation)

---

## 5. Post-Demo Cleanup

```
./deploy/teardown.sh
```

Deletes the Render service. Idempotent — safe to run twice.

---

## 6. Troubleshooting

| Symptom | Fix |
|---|---|
| `deploy.sh` prints usage and exits | You forgot `--repo <url>`. See Section 1.1. |
| Build fails with "DEMO_CHEATSHEET.md not found" | The Dockerfile uses a `.m[d]` glob fallback — if it still fails, check file name case. |
| `/health` returns 503 or slow | Free tier sleep. Hit it twice and wait 15 sec. |
| Agent answers "I can't access any systems" in Stage 2 | The OpenAPI spec didn't upload cleanly into Copilot. Re-upload from `manual_upload/2_api_specs/thalassa-demo_api.yaml`. |
| Stage 4 doesn't feel different from Stage 3 | You uploaded the wrong transcripts — only the **Stage 4** folder should be uploaded here. Check `manual_upload/4_call_transcripts/`. |
| Customer asks for an edge case not in the seed data | Don't improvise account numbers — pick one from the table in Section 4. The mock API only knows those 10. |

---

## 7. Sequence Variations

**Variation A — Short demo (15 min):**
Skip Stage 2. Go: Stage 1 → Stage 3 → Stage 4. You lose the compliance-violation beat but keep the emotional arc.

**Variation B — Technical audience:**
Open `/docs` (Swagger UI) during Stage 2 and show the spec side-by-side. Let them click through endpoints. Lingers the point that Copilot reads the spec on its own.

**Variation C — Executive audience:**
Cut all the console/technical bits. Run only two calls per stage. Spend the time on the Section 2 talking points. Land hard on the Stage 4 payoff.

---

*Generated by the Omilia Demo Data Generator. All seed data is fictional. Real deployment uses Render free tier + public GitHub repo.*

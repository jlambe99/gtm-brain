# Tier-1 Before & After Example: Meridian Health Systems ($68K)

This walkthrough shows the difference between a generic LLM prompt and running the three Tier-1 skills (`deal-health-check`, `prepare-deal-call`, and `follow-up-plan-and-write`) on the exact same fictional call (`examples/sample-b2b/sample-transcript-meridian.md`).

---

## Raw Input (What the Rep Logged in CRM)

- **Account:** Meridian Health Systems ($68,000 Enterprise Multi-Site)
- **Rep CRM Stage:** `Commit (Q2)`
- **Rep CRM Note:** *"Great demo with Hannah and Samir! They loved the clinic SOP workflow and want a pilot readout May 24. Sending SOC2 and pricing follow-up."*

---

## BEFORE: Generic LLM Output ("Summarize this call and write a follow-up email")

### Generic Summary (Dangerous Blind Spots)
- *"Strong momentum! Hannah and Samir liked the product and confirmed a May 24 readout. Deal looks on track for Q2 Commit."*
- **Missed:** Completely overlooked that CFO David Chen has never seen the business case (`call-02 @ 31:05`) and Legal needs 4 weeks after CFO approval.
- **Missed:** Buried Samir's hard InfoSec blocker requiring Okta SCIM provisioning + SOC2 + DPA before a pilot can even run (`call-02 @ 27:40`).
- **Inflated Forecast:** Rubber-stamped the rep's `Commit` tag despite Paper Process sitting at Mark 1 and Economic Buyer at Mark 2.

### Generic Follow-Up Email (Bloated, Bookkeeping-Heavy, 4 Competing Asks)
> Subject: Following up on our great call today! - Action items & next steps
>
> Hi Hannah and Samir,
>
> I hope you are both having a wonderful week! As promised on our call today, here is a comprehensive recap of everything we discussed and the action items I owe you:
>
> 1. Please send over your clinic SOP PDFs so we can review them.
> 2. Let me know when Samir can complete our security questionnaire.
> 3. Can you introduce me to David Chen this week?
> 4. Also please confirm pricing tiers and your legal redline process for May 24!
>
> Best regards, Alex

**Why this fails:** Narrates internal bookkeeping ("As promised", "I owe you"), dumps 4 heavy asks in one email, asks for internal files unprompted, and guarantees slow or stalled replies.

---

## AFTER: Tier-1 GTM Brain Skills Applied

### 1. Output of `deal-health-check` (Excerpt)

| Field | Mark (0-7) | Status | Verbatim Evidence |
|---|---|---|---|
| Identify Pain | 6 | VALIDATED | 3 of 6 clinics failed Feb retrieval drills; $180K fine exposure (`call-02 @ 08:11`) |
| Metrics | 5 | KNOWN | 420 staff hours burned in last ISO audit; CFO wants 50% cut (`call-02 @ 14:22`) |
| Decision Criteria | 6 | VALIDATED | Immutable log export, Okta SSO + SCIM, non-technical clinic edits (`call-02 @ 19:40, 27:40`) |
| Champion | 5 | KNOWN | Hannah bringing clinic leads & sharing drill summary (`call-02 @ 36:18`) |
| Decision Process | 4 | PARTIAL | May 24 readout -> InfoSec (2-3 wks) -> CFO -> Legal (4 wks) (`call-02 @ 29:52, 31:05`) |
| Competition | 4 | PARTIAL | SharePoint spreadsheets + LegacyVault (`call-01 @ 25:50`) |
| Economic Buyer | 2 | NO | CFO David Chen signs >$50K; zero direct contact or criteria confirmed (`call-02 @ 31:05`) |
| Paper Process | 1 | ATTEMPTED | No redline owner or MSA review started (`GAP`) |

- **Evidence Forecast Cap:** **Best Case** (NOT Commit - capped by Paper Process Mark 1 & Economic Buyer Mark 2).
- **Single Highest-Leverage Move:** Co-edit the 1-page CFO audit-risk case with Hannah on Thursday using her 420-hour / $180K numbers while pre-loading SOC2 + DPA into the Deal Room so Samir's 2-3 week InfoSec clock starts in parallel.

### 2. Output of `prepare-deal-call` (Paired Next-Call Prep Snippet)

| Buyer Problem | Capability / Artifact | Open Element Tested | Exact Q4 Question | Good Answer Sounds Like |
|---|---|---|---|---|
| CFO has not seen $68K ROI case (`31:05`) | 1-Page Audit Risk Case (420 hrs + $180K exposure) | Economic Buyer (Mark 2 -> 5) | "When you put $68K in front of David, what is the toughest question he asks in the first two minutes?" | Names exact CFO objection and books 15-min executive review date |
| 4-week Legal + 2-3 week InfoSec lead time (`29:52`) | Pre-loaded SOC2 Type II + Standard DPA Shelf | Paper Process (Mark 1 -> 4) | "Can Samir start the DPA check next week in parallel with the pilot so Legal does not slip Q3?" | Confirms Samir start date and Legal contact name |

### 3. Output of `follow-up-plan-and-write`

- **STATUS:** `UNSENT DRAFT - EXPLICIT HUMAN APPROVAL REQUIRED BEFORE SENDING`
- **One Buyer Action:** Confirm Thursday 20-minute working session to tighten the 1-page CFO risk case.
- **Exclusions Recorded:** Omitted full pricing matrix and Legal redline checklist (premature before CFO framing; covered live Thursday).

**Subject:** `Northstar Ops | Meridian Health - CFO Risk Case and SOC2 Pack`

**Body:**

Hi Hannah, hi Samir,

Good speaking earlier and appreciate you walking through both the clinic workflow and the Okta SCIM requirement up front.

I have added our SOC2 Type II summary, standard DPA, and Okta SCIM architecture note into your shared Deal Room so Samir can review them right away without waiting on the pilot readout.

To keep your Q3 inspection window safe given the 4-week Legal lead time, I drafted a 1-page CFO summary built around the 420 re-audit hours and the February retrieval drill exposure.

Does Thursday at 2pm work for 20 minutes to tighten that 1-pager together before you put time on David's calendar?

Best,
Alex

**Sentence-to-Source Map:**
- Okta SCIM requirement -> `call-02 @ 27:40` (Samir Nair)
- 4-week Legal lead time -> `call-02 @ 31:05` (Dr. Hannah Patel)
- 420 re-audit hours & Feb retrieval drills -> `call-02 @ 08:11`, `call-02 @ 14:22` (Dr. Hannah Patel)
- 20-minute Thursday CFO 1-pager working session -> `call-02 @ 33:40`, `call-02 @ 36:18` (Agreed live)

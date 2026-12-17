# GTM Brain: Open-Source 4-Tier Reference Architecture for Evidence-First B2B Sales Systems

GTM Brain is a modular reference architecture for building evidence-first B2B revenue workflows, sidecar Deal Graph analytics, and human-gated AI sales skills without risking customer data leaks or CRM stage inflation.

Every interactive demo in this repository runs 100% statically in the browser (GitHub Pages compatible, zero backend required) using a synthetic compliance SaaS dataset (**Northstar Ops**).

---

## Live Interactive Demos (`docs/`)

Open `docs/index.html` locally or via GitHub Pages to explore all four static pages:

| Page | File | What You Can Test In 30 Seconds |
|---|---|---|
| **Flagship Showcase Portal** | [docs/index.html](docs/index.html) | Architecture overview, interactive 4-Tier Menu, 3-Box separation, and launch cards. |
| **Full GTM Circuit X-Ray** | [docs/circuit-xray.html](docs/circuit-xray.html) | 11-stage revenue heatmap, 12 always-visible editable Core Numbers, Live What-If Antidote Simulator, 4-layer Tools & Infra topology, and 20-skill RPG Skill Tree. |
| **Jagged GTM Maturity Matrix** | [docs/maturity-matrix.html](docs/maturity-matrix.html) | 10-dimension jagged maturity diagnoser, 6 structural mismatch bypass detectors, 4-Metric PMF / 3-Metric MMF Scorecard, and 90-Day Turnaround Playbook. |
| **4-Surface Live Call Deal Room** | [docs/deal-room-demo.html](docs/deal-room-demo.html) | Pre-Call 4-Link Readiness Gate & Tactical Manoeuvring Map, Live Call Cockpit + Training Wheels, Post-Call Replay Timeline & MEDDPICC Diff, and Buyer Mutual Action Plan on **Meridian Health Systems ($68K)**. |

---

## The 4-Tier Value Menu ("Output First, Systems Underneath")

| Tier | Adoption Window | Core Promise | Included In This Reference Bundle |
|---|---|---|---|
| **Tier 1: Immediate Output** | Day 1 | Better deal judgment, pre-call plans, and one-ask follow-ups using raw transcripts and emails with zero CRM overhaul. | [tier-1-immediate-output/](tier-1-immediate-output/BEFORE-AFTER-EXAMPLE.md) (3 starter `SKILL.md` specs + Meridian Health Before/After walkthrough) |
| **Tier 2: Visual Workflows** | Week 1-2 | Replace 9 fragmented CRM tabs with one fast seller workspace built around live calls and buyer deal rooms. | [docs/deal-room-demo.html](docs/deal-room-demo.html) + [examples/sample-b2b/dialogue-tree-sample.json](examples/sample-b2b/dialogue-tree-sample.json) |
| **Tier 3: Company Ontology & Deal Graph** | Week 3-4 | End stage inflation and AI guesswork via a 46-table sidecar SQLite schema, 7-mark MEDDPICC bars, and weakest-field forecast caps. | [schema/deal-graph-ddl.sql](schema/deal-graph-ddl.sql) + [docs/maturity-matrix.html](docs/maturity-matrix.html) + [examples/sample-b2b/company-pack.json](examples/sample-b2b/company-pack.json) |
| **Tier 4: Self-Testing & Safety Loops** | Scale | Prevent silent AI drift and accidental leaks with blind AI-vs-human evals, human send gates, and fail-closed pre-commit firewalls. | [docs/circuit-xray.html](docs/circuit-xray.html) + [checks/leak_check.py](checks/leak_check.py) + [checks/validate.py](checks/validate.py) |

---

## The 3-Box Separation Architecture

Never mix generic open-source tooling with private employer playbooks or live customer records.

```text
+-----------------------------------+    +-----------------------------------+    +-----------------------------------+
|  BOX 1: GENERIC ENGINE            |    |  BOX 2: SWAPPABLE COMPANY PACK    |    |  BOX 3: LOCAL LIVE DATA & SECRETS |
|  (Public MIT or Private Personal) | -> |  (Private Company-Owned Config)   | -> |  (NEVER Committed To Any Git Repo)|
+-----------------------------------+    +-----------------------------------+    +-----------------------------------+
| - Static UI & Deal Room engine    |    | - Product limits & list pricing   |    | - Live SQLite deal databases      |
| - Empty 46-table SQLite DDL       |    | - ICP personas & proof library    |    | - Raw call transcripts & emails   |
| - 7-Mark MEDDPICC framework       |    | - Problem x Persona matrix        |    | - API keys & OAuth tokens (.env)  |
| - Generic Tier-1 starter skills   |    | - CRM field mappings              |    | - Daily private task logs         |
| - Leak firewall & validators      |    | (Replaced by examples/sample-b2b) |    | (Hard-blocked by .gitignore)      |
+-----------------------------------+    +-----------------------------------+    +-----------------------------------+
```

### Three Privacy Safety Locks
1. **Strict Repository Isolation:** Live databases, `.env` files, and raw transcripts stay outside Box 1 and are listed in `.gitignore`.
2. **External Private Denylist:** `checks/leak_check.py` loads private blocked terms from `~/.config/gtm-public-guard/denylist.txt` (kept strictly outside any Git repo) and fails closed if missing.
3. **Human Approval Boundary:** Every skill enforces explicit human review before any external email, calendar edit, or CRM write.

---

## Quickstart

### 1. Preview All 4 Static Demos Locally
```bash
python3 -m http.server 8080 --directory docs
# Open http://localhost:8080/index.html
```

### 2. Create an Empty Local Deal Graph Database
```bash
sqlite3 /tmp/sample-deal-graph.sqlite < schema/deal-graph-ddl.sql
sqlite3 /tmp/sample-deal-graph.sqlite ".tables"
```

### 3. Run the Bundle Integrity Validator
```bash
python3 checks/validate.py
```

### 4. Configure and Run the Fail-Closed Leak Firewall
Create your private external denylist outside this repository (example terms only):
```bash
mkdir -p ~/.config/gtm-public-guard
cat <<'EOF' > ~/.config/gtm-public-guard/denylist.txt
allow_email_domain:northstarops.example
allow_email_domain:meridianhealth.example
allow_email_domain:alderbank.example
allow_email_domain:kestrellogistics.example
term:my-private-employer-name
EOF

python3 checks/leak_check.py --target .
# Or as a Git pre-commit hook on staged files:
python3 checks/leak_check.py --staged
```

### 5. Test Tier-1 Skills on Sample Data
Feed [examples/sample-b2b/sample-transcript-meridian.md](examples/sample-b2b/sample-transcript-meridian.md) and [examples/sample-b2b/deals.json](examples/sample-b2b/deals.json) into:
- [tier-1-immediate-output/deal-health-check/SKILL.md](tier-1-immediate-output/deal-health-check/SKILL.md)
- [tier-1-immediate-output/prepare-deal-call/SKILL.md](tier-1-immediate-output/prepare-deal-call/SKILL.md)
- [tier-1-immediate-output/follow-up-plan-and-write/SKILL.md](tier-1-immediate-output/follow-up-plan-and-write/SKILL.md)

Compare your output against [tier-1-immediate-output/BEFORE-AFTER-EXAMPLE.md](tier-1-immediate-output/BEFORE-AFTER-EXAMPLE.md).

---

## License

MIT License. See [LICENSE](LICENSE).

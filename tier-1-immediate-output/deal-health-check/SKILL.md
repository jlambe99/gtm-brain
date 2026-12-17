---
name: deal-health-check
description: >-
  Run a single-pass, evidence-first Deal Health Check on any B2B opportunity.
  Reads saved call transcripts, email threads, CRM snapshot, and calendar state;
  grades all 8 MEDDPICC fields on the 7-mark specificity bar; applies the
  weakest-field forecast tier cap; separates verified buyer quotes from seller
  assumptions; and returns a fixed 9-part brief with one concrete next move.
  Never sends emails or writes CRM without explicit human approval.
---

# Deal Health Check (Tier 1 Reference Skill)

Answer one question cleanly in a single pass:
**"What should I do next with this deal, why, and what must I understand before doing it?"**

## Core Rules

1. **Evidence beats CRM labels.** A booked meeting or an optimistic CRM stage ("Commit") is a claim, not proof. Every qualification mark requires verbatim buyer evidence with a source citation (`call-02 @ 14:22` or `email-04`).
2. **Weakest-field forecast cap.** Score all 8 MEDDPICC fields on the 7-mark bar (`0 UNKNOWN` to `7 LOCKED`). A deal's true forecast tier is capped strictly by its weakest required field:
   - **Pipeline Only:** Pain or Metrics below Mark 3, or buyer still at `S1 Tech Curious`.
   - **Best Case:** Pain and Decision Criteria proven (`>= Mark 4`), but Economic Buyer or Paper Process unverified.
   - **Forecast:** Metrics, Economic Buyer, Decision Criteria, Decision Process, Pain, and Champion all `>= Mark 4` (`KNOWN`), and Paper Process initiated.
   - **Commit:** Every field `>= Mark 5`, Paper Process active with named legal owner, and mutual close plan dated.
3. **Never confuse asked with answered.** Drafted is not sent. Sent is not read. Asked is not answered. Agreed is not completed.
4. **Human send gate.** This skill produces an internal diagnosis and proposed next move only. Never send email, post to Slack, or edit CRM without explicit human approval of the exact final text.

## Inputs to Read First

1. Latest raw call transcript(s) with timestamps (prefer verbatim transcripts over AI summaries).
2. Email thread history (latest buyer reply, open promises, and unanswered asks).
3. Calendar state (is the next meeting actually booked, with accepted attendees?).
4. Current CRM snapshot (amount, claimed stage, close date, forecast category).
5. Company pack context (pricing tiers, product limits, and ICP qualification bars).

Stop digging once no remaining unknown could change the next move.

## Fixed 9-Part Output Format

Always return these nine sections in order, each tagged with confidence (`High`, `Medium`, or `Low`) and a one-line reason:

1. **The Move:** One concrete next touch and the single buyer ask it carries (who answers, what gap it closes, target date).
2. **Where We Are:** Evidence-based stage vs CRM claimed stage, 8-field MEDDPICC 7-mark table, weakest-field forecast cap, awareness rung (`S0`-`S4`), and next meeting status.
3. **What the Move Must Achieve:** The specific buyer reply or decision unlocked and the time window.
4. **What They Already Gave Us:** Verbatim buyer quotes and facts with call timestamps or email dates.
5. **What Is Still Unclear:** Open gaps ranked by whether each would change the next move.
6. **What Not to Promise:** Product boundaries, pricing anchors already stated, and commercial guardrails.
7. **Asks So Far:** Prior seller asks, how they were framed, and how the buyer responded (`answered`, `partial`, `deferred`, `refused`, `silent`).
8. **Why It Is or Is Not Moving:** Pattern diagnosis (`not engaging`, `agreeing without acting`, `single-threaded`, or `hidden technical/legal gate`) with competing explanations kept visible.
9. **Sources Checked and Not Checked:** Exact files/calls read and any missing source routes (missing retrieval is never treated as missing buyer pain).

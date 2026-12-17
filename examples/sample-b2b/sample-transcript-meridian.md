# Sample Call Transcript: Meridian Health Systems (call-02)

- **Deal:** Meridian Health Systems ($68,000 Enterprise Multi-Site Pilot)
- **Date:** 2026-04-11
- **Call Type:** Solution Proof & Technical Scope
- **Vendor:** Northstar Ops (100% fictional B2B Compliance SaaS)
- **Attendees:**
  - Alex Morgan (AE, `alex.morgan@northstarops.example`)
  - Dr. Hannah Patel (VP Quality & Compliance, `hannah.patel@meridianhealth.example`)
  - Samir Nair (IT Systems Lead, `samir.nair@meridianhealth.example`)

---

## Key Timestamped Moments

**[00:45] Alex Morgan:** Thanks for bringing Samir along today, Hannah. Last time we agreed to walk through how clinic leads update SOPs without breaking audit trails, then verify your IT requirements so there are no surprises later. Still the right agenda?

**[01:12] Dr. Hannah Patel:** Yes, spot on. We want to see the clinic-manager view first, then let Samir check identity and export security.

**[08:11] Dr. Hannah Patel:** Just to ground Samir in why we are looking now: three of our six outpatient clinics failed internal evidence retrieval drills in February. Clinic leads edited safety SOPs in 14 local PDFs, and nobody could prove which staff acknowledged version 4. If an external ISO inspector hits that in Q3, our compliance fine exposure is roughly $180,000.

**[14:22] Dr. Hannah Patel:** Even without a fine, our last ISO re-audit burned 420 staff hours across six clinics just chasing sign-off sheets and screenshots. Our CFO told me directly he wants that audit-prep burden cut by at least 50% before Q3 inspection.

**[19:40] Dr. Hannah Patel:** On the clinic side, three things are non-negotiable for us: immutable audit log exports an inspector can verify in two clicks, Okta SSO so nurses do not juggle another password, and editing simple enough that non-technical clinic leads can publish updates without filing an IT ticket.

**[24:15] Alex Morgan:** Let me show that exact clinic-lead edit and version-acknowledgement trail live, then hand straight to Samir on identity and logs.

**[27:40] Samir Nair:** The clinic workflow looks clean, and Okta SAML SSO is good. One thing I need to flag early: we onboard 30 to 40 rotating clinicians a quarter. Manual seat deprovisioning will not pass InfoSec review. We need automated Okta SCIM provisioning plus your latest SOC2 Type II report and standard DPA before I can clear a 3-clinic pilot.

**[29:18] Alex Morgan:** Good catch, Samir. Okta SCIM is included in our Enterprise Multi-Site tier, and I can place our SOC2 Type II summary and DPA directly in a shared Deal Room today. On the last tool your team bought touching staff data, how many weeks did InfoSec take between receiving SOC2 and sign-off?

**[29:52] Samir Nair:** Usually two to three weeks if the DPA is clean, longer if Legal has to redline custom data-retention terms.

**[31:05] Dr. Hannah Patel:** On timing, we want a pilot readout on May 24. Just being transparent: anything above $50,000 has to be signed by our CFO, David Chen. He knows we are looking at audit automation, but he has not seen a formal business case or pricing yet, and Procurement/Legal typically takes about four weeks once he approves.

**[33:40] Alex Morgan:** Appreciate the transparency, Hannah. If Legal needs four weeks after CFO approval and you want clinics live before Q3 inspection, waiting until after the pilot readout to brief David puts your Q3 window at risk. Would it help if we spend 20 minutes on Thursday co-editing a 1-page CFO audit-risk case using your 420-hour baseline and the $180K fine exposure?

**[36:18] Dr. Hannah Patel:** Yes, that would actually help a lot. I can share our sanitized February drill summary ahead of Thursday so the numbers are right, and once we tighten the 1-pager I will put 15 minutes on David's calendar.

**[38:02] Alex Morgan:** Perfect. I will send over a quick note after this call with the Deal Room link containing the SOC2 and DPA pack for Samir, and a single confirmation for Thursday's 20-minute working session.

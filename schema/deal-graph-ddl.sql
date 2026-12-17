-- GTM Brain Deal Graph Reference Schema (SQLite DDL Only - Zero Data Rows)
-- Objects: 46 tables, 18 views, 43 indexes
-- Purpose: Sidecar analytical schema joining CRM objects, email threads,
--          call transcripts, question grades, and typed deal-graph links.
-- Usage:   sqlite3 deal-graph-sample.sqlite < schema/deal-graph-ddl.sql


-- ===========================================================================
-- TABLES
-- ===========================================================================

CREATE TABLE account_ledger (company_id TEXT PRIMARY KEY, first_win_deal_id TEXT,
          first_win_date TEXT, first_win_motion TEXT, land_deal_id TEXT, land_date TEXT, land_acv_usd REAL, land_currency TEXT,
          land_licences REAL, land_size_band TEXT, land_days_to_close REAL, land_days_contracting_compliance REAL,
          expansion_wins INTEGER, expansion_acv_usd REAL, expansion_non_usd_wins INTEGER, expansion_licences REAL,
          first_expansion_date TEXT, days_land_to_first_expansion REAL, expansions_with_contracting_compliance INTEGER,
          renewal_wins INTEGER, channel_wins INTEGER, other_wins INTEGER) STRICT;

CREATE TABLE call_assessments (
        meeting_key TEXT PRIMARY KEY,
        call_key TEXT NOT NULL,
        deal_id TEXT NOT NULL DEFAULT '',
        deal_slug TEXT NOT NULL DEFAULT '',
        company_id TEXT NOT NULL DEFAULT '',
        call_date TEXT NOT NULL DEFAULT '',
        seller TEXT NOT NULL DEFAULT '',
        channel TEXT NOT NULL DEFAULT '',
        rep_function TEXT NOT NULL DEFAULT '',
        call_kind TEXT NOT NULL DEFAULT '',
        call_stage TEXT NOT NULL DEFAULT '',
        account_motion TEXT NOT NULL DEFAULT '',
        touch_seq_company INTEGER NOT NULL DEFAULT 1,
        touch_seq_contact INTEGER NOT NULL DEFAULT 1,
        call_disposition TEXT NOT NULL DEFAULT '',
        pre_close_eligible INTEGER NOT NULL DEFAULT 1,
        awareness_stage TEXT NOT NULL DEFAULT 'unknown',
        awareness_dims_json TEXT NOT NULL DEFAULT '{}',
        measured_before_demo INTEGER NOT NULL DEFAULT 0,
        content_maturity TEXT NOT NULL DEFAULT 'unknown',
        kt_stage TEXT NOT NULL DEFAULT 'unknown',
        workflow_bottleneck_view TEXT NOT NULL DEFAULT 'unknown',
        buying_scenario TEXT NOT NULL DEFAULT 'unknown',
        camp TEXT NOT NULL DEFAULT 'unknown',
        real_problem_verdict TEXT NOT NULL DEFAULT 'unknown',
        backing_quote TEXT NOT NULL DEFAULT '',
        backing_ts TEXT NOT NULL DEFAULT '',
        source_origin TEXT NOT NULL DEFAULT 'batch_extract',
        run_id TEXT NOT NULL DEFAULT '',
        outcome_blind INTEGER NOT NULL DEFAULT 1,
        synced_at TEXT NOT NULL
    , native_call_id TEXT NOT NULL DEFAULT '') STRICT;

CREATE TABLE call_question_grades (
        unit_id TEXT PRIMARY KEY,
        meeting_key TEXT NOT NULL,
        deal_id TEXT NOT NULL DEFAULT '',
        deal_slug TEXT NOT NULL DEFAULT '',
        call_key TEXT NOT NULL,
        call_date TEXT NOT NULL,
        meeting_seq_num INTEGER NOT NULL DEFAULT 1,
        meeting_type TEXT NOT NULL,
        seller TEXT NOT NULL,
        d INTEGER NOT NULL,
        tg TEXT NOT NULL,
        f TEXT NOT NULL,
        an INTEGER NOT NULL,
        fo INTEGER NOT NULL,
        lv INTEGER NOT NULL,
        qs TEXT NOT NULL,
        q_text TEXT NOT NULL,
        reply TEXT NOT NULL,
        ts TEXT NOT NULL,
        m TEXT NOT NULL,
        pr TEXT NOT NULL DEFAULT '',
        c TEXT NOT NULL DEFAULT '',
        c2 TEXT NOT NULL DEFAULT '',
        ct TEXT NOT NULL DEFAULT '',
        cq TEXT NOT NULL DEFAULT '',
        cq_ok INTEGER NOT NULL DEFAULT 0,
        cf TEXT NOT NULL DEFAULT '',
        nx TEXT NOT NULL DEFAULT '',
        fx INTEGER,
        vague_family TEXT NOT NULL DEFAULT '',
        not_vague_artifact INTEGER NOT NULL DEFAULT 0,
        origin TEXT NOT NULL DEFAULT 'rep_asked',
        ladder_row_id TEXT NOT NULL DEFAULT '',
        run_id TEXT NOT NULL,
        synced_at TEXT NOT NULL,
        company_id TEXT NOT NULL DEFAULT '',
        call_stage TEXT NOT NULL DEFAULT '',
        exchange_kind TEXT NOT NULL DEFAULT '',
        objection_id TEXT NOT NULL DEFAULT '',
        objection_class TEXT NOT NULL DEFAULT '',
        turn_outcome TEXT NOT NULL DEFAULT '',
        speaker_persona_id TEXT NOT NULL DEFAULT ''
    , native_call_id TEXT NOT NULL DEFAULT '') STRICT;

CREATE TABLE company_detail (company_id TEXT PRIMARY KEY, employees TEXT, annual_revenue TEXT,
          industry TEXT, country TEXT, parent_company_id TEXT, num_associated_deals TEXT, source_id TEXT NOT NULL) STRICT;

CREATE TABLE company_industry (company_id TEXT PRIMARY KEY, company_name TEXT, hubspot_industry TEXT, hubspot_market_id TEXT, hubspot_industry_id TEXT, hubspot_check TEXT NOT NULL, apollo_industry TEXT, market_id TEXT, market TEXT, industry_id TEXT, industry TEXT, sub_industry_id TEXT, sub_industry TEXT, naics_2022 TEXT, sic_1987 TEXT, uk_sic_2007 TEXT, agreement TEXT NOT NULL, groups_agreeing INTEGER NOT NULL, within_group_conflict INTEGER NOT NULL, other_answers TEXT NOT NULL, sources_n INTEGER NOT NULL, status TEXT NOT NULL, rule_sha256 TEXT NOT NULL, validated_by TEXT, validated_on TEXT, taxonomy_sha256 TEXT NOT NULL, register_sha256 TEXT NOT NULL, profile_source_id TEXT, code_status TEXT NOT NULL) STRICT;

CREATE TABLE company_industry_obs (company_id TEXT NOT NULL, source TEXT NOT NULL, source_group TEXT NOT NULL, raw_label TEXT, market_id TEXT, industry_id TEXT, sub_industry_id TEXT, naics_2022 TEXT, confidence TEXT, evidence TEXT, status TEXT NOT NULL, validated_by TEXT, validated_on TEXT, register_ref TEXT, PRIMARY KEY(company_id, source)) STRICT;

CREATE TABLE coverage (
 category TEXT NOT NULL, entry_id TEXT NOT NULL,
 status TEXT NOT NULL CHECK(status IN ('validated','partial','missing','stale','conflicting')),
 observed INTEGER NOT NULL, validated INTEGER NOT NULL, missing INTEGER NOT NULL,
 stale INTEGER NOT NULL, conflicting INTEGER NOT NULL, partial INTEGER NOT NULL,
 details TEXT NOT NULL, task_ref TEXT NOT NULL,
 PRIMARY KEY(category,entry_id), CHECK(observed>=validated)
) STRICT;

CREATE TABLE deal_detail (deal_id TEXT PRIMARY KEY, of_licenses TEXT,
          security_review_completed TEXT, legal_review_completed TEXT, vendor_status TEXT, company_id TEXT, employees TEXT,
          annual_revenue TEXT, industry TEXT, country TEXT, parent_company_id TEXT, days_discovery REAL, days_prove_value REAL,
          days_free_trial REAL, days_proposal REAL, days_contracting_compliance REAL, days_awaiting_signature REAL,
          days_on_hold REAL, source_id TEXT NOT NULL) STRICT;

CREATE TABLE deal_graph_processing_status (
        entity_key TEXT PRIMARY KEY,
        funnel_layer TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        entity_name TEXT NOT NULL,
        account_name TEXT NOT NULL DEFAULT '',
        deal_id TEXT NOT NULL DEFAULT '',
        deal_slug TEXT NOT NULL DEFAULT '',
        motion TEXT NOT NULL,
        processing_stage TEXT NOT NULL,
        missing_reason TEXT NOT NULL DEFAULT '',
        recommended_next_step TEXT NOT NULL DEFAULT '',
        activity_date TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL DEFAULT '',
        closed_at TEXT NOT NULL DEFAULT '',
        acv_usd REAL,
        snippet_count INTEGER NOT NULL DEFAULT 0,
        recordings_available INTEGER NOT NULL DEFAULT 0,
        transcripts_pulled INTEGER NOT NULL DEFAULT 0,
        source_system TEXT NOT NULL DEFAULT '',
        synced_at TEXT NOT NULL
    );

CREATE TABLE deal_graph_source_freshness (
        source_key TEXT PRIMARY KEY,
        source_label TEXT NOT NULL,
        row_count INTEGER NOT NULL DEFAULT 0,
        min_date TEXT NOT NULL DEFAULT '',
        max_date TEXT NOT NULL DEFAULT '',
        last_pulled_at TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'ok',
        boundary_note TEXT NOT NULL DEFAULT '',
        synced_at TEXT NOT NULL
    );

CREATE TABLE deal_key_map (
        deal_slug TEXT PRIMARY KEY,
        deal_id TEXT UNIQUE,
        journey_id TEXT NOT NULL DEFAULT '',
        company_id TEXT NOT NULL DEFAULT '',
        synced_at TEXT NOT NULL
    ) STRICT;

CREATE TABLE deal_money (deal_id TEXT PRIMARY KEY, currency TEXT, fx_rate TEXT,
          amount_raw TEXT, amount_usd REAL, acv_raw TEXT, acv_currency TEXT, acv_usd REAL, acv_source TEXT NOT NULL,
          fx_flag TEXT, tcv_raw TEXT, arr_raw TEXT, source_id TEXT NOT NULL) STRICT;

CREATE TABLE deal_motion_tags (
          deal_id TEXT PRIMARY KEY, pipeline_id TEXT, deal_type_raw TEXT, dealname TEXT,
          plan_marker TEXT NOT NULL, sales_motion TEXT NOT NULL, segment TEXT NOT NULL,
          customer_status TEXT NOT NULL, earlier_win_deal_id TEXT, rule_sha256 TEXT NOT NULL,
          source_id TEXT NOT NULL, raw_path TEXT NOT NULL, raw_sha256 TEXT NOT NULL,
          licence_count REAL, licence_source TEXT, size_band TEXT, services_only INTEGER) STRICT;

CREATE TABLE deal_next_actions (deal_key TEXT PRIMARY KEY, evidence_step TEXT, crm_step TEXT, end_state TEXT,
 touch_kind TEXT, touch_ref TEXT, due TEXT, route TEXT, gate_test TEXT, test_answer TEXT, row_id TEXT, ask_person TEXT,
 computed_at TEXT, source_ref TEXT NOT NULL) STRICT;

CREATE TABLE deal_snippets (
        snippet_id TEXT PRIMARY KEY,
        deal_slug TEXT NOT NULL,
        deal_name TEXT NOT NULL,
        deal_status TEXT NOT NULL,
        node_id TEXT NOT NULL,
        snippet_type TEXT NOT NULL,
        title_or_label TEXT NOT NULL,
        summary_text TEXT NOT NULL,
        verbatim_quote TEXT NOT NULL,
        speaker TEXT NOT NULL,
        source_ref TEXT NOT NULL,
        occurred_at TEXT NOT NULL,
        evidence_mark TEXT NOT NULL,
        safe_to_name INTEGER NOT NULL DEFAULT 0,
        synced_at TEXT NOT NULL
    , proof_clearance TEXT NOT NULL DEFAULT 'red_internal_only', source_origin TEXT NOT NULL DEFAULT 'pipeline_graph', company_id TEXT NOT NULL DEFAULT '', deal_id TEXT NOT NULL DEFAULT '', meeting_key TEXT NOT NULL DEFAULT '', call_kind TEXT NOT NULL DEFAULT '', call_stage TEXT NOT NULL DEFAULT '', theme_id TEXT NOT NULL DEFAULT '', theme_status TEXT NOT NULL DEFAULT 'pending_r112_freeze', run_id TEXT NOT NULL DEFAULT '', problem_thread_id TEXT NOT NULL DEFAULT '', problem_family_id TEXT NOT NULL DEFAULT '', stance TEXT NOT NULL DEFAULT '', speaker_persona_id TEXT NOT NULL DEFAULT '', speaker_buying_role TEXT NOT NULL DEFAULT '', stack_ids_json TEXT NOT NULL DEFAULT '[]', specificity_passed INTEGER NOT NULL DEFAULT 0, origin TEXT NOT NULL DEFAULT '', answer_polarity TEXT NOT NULL DEFAULT '', ob_code TEXT NOT NULL DEFAULT '', behaviour_layer TEXT NOT NULL DEFAULT '', funded_behaviour INTEGER NOT NULL DEFAULT 0, speaker_contact_id TEXT NOT NULL DEFAULT '', vague_family TEXT NOT NULL DEFAULT '', signal_id TEXT NOT NULL DEFAULT '', trigger_visibility TEXT NOT NULL DEFAULT '', public_proxy TEXT NOT NULL DEFAULT '', is_dated INTEGER NOT NULL DEFAULT 0, native_call_id TEXT NOT NULL DEFAULT '');

CREATE TABLE evidence_requirements (
 requirement_id TEXT PRIMARY KEY, stage_id TEXT NOT NULL REFERENCES sales_stages(stage_id),
 label TEXT NOT NULL, definition_sha256 TEXT NOT NULL, definition TEXT NOT NULL,
 task_ref TEXT NOT NULL REFERENCES task_references(task_id)
) STRICT;

CREATE TABLE field_mappings (
 mapping_id TEXT PRIMARY KEY, source_id TEXT REFERENCES source_versions(source_id),
 object_type TEXT, field_name TEXT NOT NULL, source_field TEXT, declared_type TEXT,
 definition_ref TEXT NOT NULL
) STRICT;

CREATE TABLE field_observations (
 source_id TEXT NOT NULL REFERENCES source_versions(source_id), object_type TEXT NOT NULL,
 field_name TEXT NOT NULL, present INTEGER NOT NULL, missing INTEGER NOT NULL,
 min_date TEXT, max_date TEXT, invalid_dates INTEGER NOT NULL DEFAULT 0,
 PRIMARY KEY(source_id,object_type,field_name)
) STRICT;

CREATE TABLE field_values (
 record_key TEXT NOT NULL REFERENCES records(record_key), field_name TEXT NOT NULL,
 value_json TEXT NOT NULL CHECK(json_valid(value_json)),
 value_state TEXT NOT NULL CHECK(value_state IN ('present','missing','excluded')),
 PRIMARY KEY(record_key,field_name)
) STRICT, WITHOUT ROWID;

CREATE TABLE gate_test_answers (deal_key TEXT NOT NULL, test_id TEXT NOT NULL, answered_by TEXT NOT NULL,
 exit_id TEXT NOT NULL, spine_stage TEXT NOT NULL, sales_stage_id TEXT REFERENCES sales_stages(stage_id), blocking INTEGER NOT NULL,
 answer TEXT NOT NULL CHECK(answer IN ('yes','no','unsure','skipped')), reason TEXT, answered_at TEXT, source_ref TEXT NOT NULL,
 PRIMARY KEY(deal_key,test_id,answered_by)) STRICT;

CREATE TABLE gate_test_events (deal_key TEXT NOT NULL, test_id TEXT NOT NULL, answered_by TEXT NOT NULL,
 answer TEXT NOT NULL, answered_at TEXT NOT NULL, source_ref TEXT NOT NULL, PRIMARY KEY(deal_key,test_id,answered_by,answered_at)) STRICT;

CREATE TABLE gate_test_evidence (deal_key TEXT NOT NULL, test_id TEXT NOT NULL, answered_by TEXT NOT NULL,
 ref TEXT NOT NULL, kind TEXT NOT NULL CHECK(kind IN ('row','evidence')), PRIMARY KEY(deal_key,test_id,answered_by,ref,kind)) STRICT;

CREATE TABLE industry_attribute_scores (node_id TEXT NOT NULL, attribute TEXT NOT NULL, score INTEGER, reason TEXT, status TEXT NOT NULL, as_of TEXT, PRIMARY KEY(node_id, attribute)) STRICT;

CREATE TABLE industry_nodes (node_id TEXT PRIMARY KEY, level TEXT NOT NULL, parent_id TEXT, label TEXT NOT NULL, market_id TEXT NOT NULL, naics_2022 TEXT, sic_1987 TEXT, uk_sic_2007 TEXT, family TEXT, note TEXT) STRICT;

CREATE TABLE line_item_skus (line_item_id TEXT PRIMARY KEY, deal_id TEXT, name TEXT,
          quantity TEXT, price TEXT, amount TEXT, acv TEXT, arr TEXT, currency TEXT, created TEXT, category TEXT NOT NULL,
          family TEXT NOT NULL, licences REAL, rule TEXT NOT NULL, source_id TEXT NOT NULL) STRICT;

CREATE TABLE links (
 link_key TEXT PRIMARY KEY, source_id TEXT NOT NULL REFERENCES source_versions(source_id),
 locator TEXT NOT NULL, relationship_type TEXT NOT NULL REFERENCES relationship_types(relationship_type),
 from_type TEXT, from_id TEXT, to_type TEXT, to_id TEXT, namespace TEXT NOT NULL,
 resolved INTEGER NOT NULL DEFAULT 0 CHECK(resolved IN (0,1)),
 conflict INTEGER NOT NULL DEFAULT 0, validation_receipt TEXT, validation_basis TEXT
) STRICT;

CREATE TABLE meeting_participants (
        meeting_key TEXT NOT NULL,
        contact_id TEXT NOT NULL,
        speaker_name TEXT NOT NULL DEFAULT '',
        side TEXT NOT NULL DEFAULT '',
        role_hint TEXT NOT NULL DEFAULT '',
        PRIMARY KEY (meeting_key, contact_id)
    ) STRICT;

CREATE TABLE meeting_processing_status (
        meeting_key TEXT PRIMARY KEY,
        start_at TEXT NOT NULL,
        title TEXT NOT NULL,
        sellers TEXT NOT NULL,
        medium TEXT NOT NULL,
        deal_slug TEXT NOT NULL,
        has_transcript INTEGER NOT NULL DEFAULT 0,
        linked_to_deal INTEGER NOT NULL DEFAULT 0,
        l1_general_done INTEGER NOT NULL DEFAULT 0,
        l2_meddpicc_done INTEGER NOT NULL DEFAULT 0,
        l3_snippets_done INTEGER NOT NULL DEFAULT 0,
        highest_level TEXT NOT NULL,
        snippet_count INTEGER NOT NULL DEFAULT 0,
        missing_reason TEXT NOT NULL,
        recommended_next_step TEXT NOT NULL,
        synced_at TEXT NOT NULL
    );

CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL) STRICT;

CREATE TABLE object_state (object TEXT PRIMARY KEY, kind TEXT, node TEXT, state TEXT, next_touch TEXT, task_id TEXT, leaf TEXT, tier INTEGER, due TEXT, owner TEXT, timer TEXT, drift INTEGER, run_id TEXT, updated_at TEXT);

CREATE TABLE object_types (
 object_type TEXT PRIMARY KEY, meaning TEXT NOT NULL, definition_ref TEXT NOT NULL,
 task_ref TEXT NOT NULL
) STRICT;

CREATE TABLE observed_dates (
 record_key TEXT NOT NULL REFERENCES records(record_key), field_name TEXT NOT NULL,
 raw_value TEXT, normalized_at TEXT, valid INTEGER NOT NULL CHECK(valid IN (0,1)),
 in_study INTEGER CHECK(in_study IN (0,1)), mature_30d INTEGER CHECK(mature_30d IN (0,1)),
 PRIMARY KEY(record_key,field_name)
) STRICT, WITHOUT ROWID;

CREATE TABLE records (
 record_key TEXT PRIMARY KEY, source_id TEXT NOT NULL REFERENCES source_versions(source_id),
 locator TEXT NOT NULL, object_type TEXT NOT NULL REFERENCES object_types(object_type),
 native_id TEXT, namespace TEXT NOT NULL, grain TEXT NOT NULL, row_sha256 TEXT NOT NULL,
 missing_id INTEGER NOT NULL CHECK(missing_id IN (0,1)), conflict INTEGER NOT NULL DEFAULT 0,
 validation_receipt TEXT, validation_basis TEXT,
 UNIQUE(source_id,locator,object_type)
) STRICT;

CREATE TABLE relationship_types (
 relationship_type TEXT PRIMARY KEY, meaning TEXT NOT NULL, definition_ref TEXT NOT NULL,
 task_ref TEXT NOT NULL
) STRICT;

CREATE TABLE requirement_candidates (
 requirement_id TEXT NOT NULL REFERENCES evidence_requirements(requirement_id),
 record_key TEXT NOT NULL REFERENCES records(record_key),
 PRIMARY KEY(requirement_id,record_key)
) STRICT;

CREATE TABLE requirement_coverage (
 requirement_id TEXT PRIMARY KEY REFERENCES evidence_requirements(requirement_id),
 receipt_id TEXT NOT NULL, expected_entries INTEGER NOT NULL CHECK(expected_entries>=0),
 population_ref TEXT NOT NULL, query_ref TEXT NOT NULL, evidence_refs TEXT NOT NULL
) STRICT;

CREATE TABLE requirement_field_checks (
 requirement_id TEXT NOT NULL REFERENCES evidence_requirements(requirement_id),
 field_name TEXT NOT NULL, binding_state TEXT NOT NULL
   CHECK(binding_state IN ('bound','definition_only','mapping_needed','invalid_binding')),
 mapping_ids TEXT NOT NULL, candidate_mapping_ids TEXT NOT NULL,
 observed_present INTEGER, observed_missing INTEGER,
 PRIMARY KEY(requirement_id,field_name)
) STRICT;

CREATE TABLE requirement_reviews (
 requirement_id TEXT NOT NULL, record_key TEXT NOT NULL,
 result TEXT NOT NULL CHECK(result IN ('reviewed','validated','rejected','contradicted','unknown')),
 receipt_id TEXT NOT NULL, reviewer TEXT NOT NULL, reviewed_at TEXT NOT NULL,
 evidence_refs TEXT NOT NULL,
 PRIMARY KEY(requirement_id,record_key),
 FOREIGN KEY(requirement_id,record_key) REFERENCES requirement_candidates(requirement_id,record_key)
) STRICT;

CREATE TABLE review_evidence (deal_id TEXT PRIMARY KEY, deal_type_raw TEXT,
          customer_status TEXT, crm_flag TEXT NOT NULL, vendor_text TEXT NOT NULL, vendor_status_raw TEXT,
          transcript TEXT NOT NULL, calls_scanned INTEGER NOT NULL, transcript_hits INTEGER NOT NULL,
          days_contracting_compliance REAL, review_status TEXT NOT NULL, conflict INTEGER NOT NULL, stage_time_only INTEGER NOT NULL,
          evidence_refs TEXT NOT NULL, rule_sha256 TEXT NOT NULL) STRICT;

CREATE TABLE sales_stages (
 stage_id TEXT PRIMARY KEY, parent_id TEXT REFERENCES sales_stages(stage_id),
 label TEXT NOT NULL, position INTEGER NOT NULL, definition TEXT NOT NULL
) STRICT;

CREATE TABLE seller_meeting (
 meeting_key TEXT PRIMARY KEY, start TEXT, end_at TEXT, title TEXT, sellers TEXT, kind TEXT, medium TEXT,
 sources TEXT, calendar_event_id TEXT, gong_call_id TEXT, granola_id TEXT, hubspot_meeting_id TEXT,
 company TEXT, outside_domains TEXT, records TEXT, deal_ids TEXT, stage TEXT, hubspot_outcome TEXT, held TEXT,
 ended INTEGER, in_deal_graph INTEGER, in_graph_records TEXT, in_inventory_native TEXT, transcript TEXT, gap TEXT,
 first_seen TEXT, updated_at TEXT, row_json TEXT);

CREATE TABLE seller_meeting_meta (key TEXT PRIMARY KEY, value TEXT);

CREATE TABLE source_plans (
 source_id TEXT PRIMARY KEY REFERENCES source_versions(source_id), definition TEXT NOT NULL
 CHECK(json_valid(definition))
) STRICT;

CREATE TABLE source_versions (
 source_id TEXT PRIMARY KEY, path TEXT, sha256 TEXT CHECK(sha256 IS NULL OR length(sha256)=64),
 format TEXT NOT NULL, snapshot_at TEXT, read_state TEXT NOT NULL,
 status TEXT NOT NULL CHECK(status IN ('validated','partial','missing','stale','conflicting')),
 observed_rows INTEGER NOT NULL DEFAULT 0 CHECK(observed_rows>=0),
 validated_entries INTEGER NOT NULL DEFAULT 0 CHECK(validated_entries>=0),
 expected_sha256 TEXT, limitations TEXT NOT NULL, task_ref TEXT NOT NULL
) STRICT;

CREATE TABLE stage_memberships (
 stage_id TEXT NOT NULL REFERENCES sales_stages(stage_id), category TEXT NOT NULL,
 entry_id TEXT NOT NULL, role TEXT NOT NULL CHECK(role IN ('required','shared')),
 PRIMARY KEY(stage_id,category,entry_id)
) STRICT;

CREATE TABLE task_references (
 task_id TEXT PRIMARY KEY, title TEXT NOT NULL, owner TEXT NOT NULL, route TEXT NOT NULL,
 dependencies TEXT NOT NULL, finish_condition TEXT NOT NULL, canon_ref TEXT NOT NULL
) STRICT;

-- ===========================================================================
-- VIEWS
-- ===========================================================================

CREATE VIEW calculation_contracts AS
 SELECT q.requirement_id,q.stage_id,q.task_ref,
 json_extract(q.definition,'$.computed_outcome.calculation_id') AS calculation_id,
 json_extract(q.definition,'$.computed_outcome') AS definition
 FROM evidence_requirements q;

CREATE VIEW d1a_deal_observations AS
 SELECT *,json_extract(fields_json,'$.pipeline_id') AS pipeline_id,
 json_extract(fields_json,'$.deal_stage_id') AS deal_stage_id,
 json_extract(fields_json,'$.deal_type_raw') AS deal_type_raw,
 json_extract(fields_json,'$.owner_id') AS owner_id,
 json_extract(fields_json,'$.created_at') AS created_at,
 json_extract(fields_json,'$.close_at') AS close_at,
 json_extract(fields_json,'$."source_record.hs_is_closed_won"') AS is_won,
 json_extract(fields_json,'$."source_record.hs_is_closed_lost"') AS is_lost,
 json_extract(fields_json,'$."source_record.hs_analytics_source"') AS source_raw,
 json_extract(fields_json,'$."source_record.deal_currency_code"') AS currency_code,
 json_extract(fields_json,'$.deal_acv_native_raw') AS acv_raw
 FROM d1a_observations WHERE object_type='deal';

CREATE VIEW d1a_duplicate_review AS
 SELECT namespace,object_type,native_id,observed_at,count(*) AS observations,
 sum(conflict) AS conflicting_observations,group_concat(record_key) AS record_keys
 FROM d1a_observations GROUP BY namespace,object_type,native_id,observed_at HAVING count(*)>1;

CREATE VIEW d1a_observations AS
 SELECT r.*,json_extract(r.fields_json,'$.observed_at') AS observed_at,
 json_extract(r.fields_json,'$.native_modified_at') AS native_modified_at
 FROM normalized_records r WHERE r.source_id LIKE 'd1a.%';

CREATE VIEW date_ranges AS
 SELECT r.source_id, r.object_type, d.field_name, count(*) AS observed,
 min(normalized_at) AS min_date, max(normalized_at) AS max_date,
 sum(valid=0) AS invalid_dates, sum(in_study=1) AS in_study, sum(mature_30d=1) AS mature_30d
 FROM observed_dates d JOIN records r USING(record_key)
 GROUP BY r.source_id,r.object_type,d.field_name;

CREATE VIEW duplicate_ids AS
 SELECT source_id,object_type,namespace,native_id,count(*) AS occurrences,
 count(DISTINCT row_sha256) AS distinct_versions FROM records
 WHERE native_id IS NOT NULL GROUP BY source_id,object_type,namespace,native_id HAVING count(*)>1;

CREATE VIEW field_work AS
 SELECT 'field.'||f.requirement_id||'.'||f.field_name AS field_work_id,
 f.*,q.stage_id,q.task_ref,
 json_extract(q.definition,'$.field_resolution_plan') AS repair_plan
 FROM requirement_field_checks f JOIN evidence_requirements q USING(requirement_id);

CREATE VIEW normalized_records AS
 SELECT r.*,s.path AS source_path,s.sha256 AS source_sha256,
 (SELECT json_group_object(v.field_name,json(v.value_json)) FROM field_values v
  WHERE v.record_key=r.record_key AND v.value_state!='excluded') AS fields_json
 FROM records r JOIN source_versions s USING(source_id);

CREATE VIEW object_counts AS
 SELECT t.object_type, t.meaning, t.definition_ref, t.task_ref,
 count(r.record_key) AS observed,
 count(DISTINCT CASE WHEN r.native_id IS NOT NULL THEN r.namespace||':'||r.native_id END) AS unique_ids,
 coalesce(sum(r.validation_receipt IS NOT NULL),0) AS validated,
 coalesce(sum(r.missing_id),0) AS missing_ids
 FROM object_types t LEFT JOIN records r USING(object_type) GROUP BY t.object_type;

CREATE VIEW relationship_counts AS
 SELECT t.relationship_type, t.meaning, t.definition_ref, t.task_ref,
 count(l.link_key) AS observed, coalesce(sum(l.validation_receipt IS NOT NULL),0) AS validated,
 coalesce(sum(l.resolved=0),0) AS unresolved
 FROM relationship_types t LEFT JOIN links l USING(relationship_type) GROUP BY t.relationship_type;

CREATE VIEW required_outcomes AS
 SELECT requirement_id,stage_id,
 json_extract(definition,'$.computed_outcome.id') AS outcome_id,
 json_extract(definition,'$.computed_outcome.question') AS question,
 json_extract(definition,'$.computed_outcome.query_ref') AS query_ref,
 json_extract(definition,'$.computed_outcome.query_state') AS query_state
 FROM evidence_requirements;

CREATE VIEW requirement_counts AS
 SELECT q.requirement_id,q.stage_id,q.label,q.task_ref,
 count(c.record_key) AS observed_candidates,
 count(v.record_key) AS reviewed,
 coalesce(sum(v.result='validated'),0) AS validated,
 coalesce(sum(v.result='rejected'),0) AS rejected,
 coalesce(sum(v.result='contradicted'),0) AS contradicted,
 coalesce(sum(v.result='unknown'),0) AS unknown
 FROM evidence_requirements q LEFT JOIN requirement_candidates c USING(requirement_id)
 LEFT JOIN requirement_reviews v USING(requirement_id,record_key)
 GROUP BY q.requirement_id;

CREATE VIEW stage_object_counts AS
 SELECT m.stage_id,m.role,o.* FROM stage_memberships m
 JOIN object_counts o ON o.object_type=m.entry_id WHERE m.category='objects';

CREATE VIEW stage_relationship_counts AS
 SELECT m.stage_id,m.role,r.*,r.observed-r.unresolved AS linked
 FROM stage_memberships m JOIN relationship_counts r ON r.relationship_type=m.entry_id
 WHERE m.category='relationships';

CREATE VIEW status_counts AS
 SELECT category,status,count(*) AS categories,sum(observed) AS observed_entries,
 sum(validated) AS validated_entries FROM coverage GROUP BY category,status;

CREATE VIEW unmatched_links AS SELECT * FROM links WHERE resolved=0;

CREATE VIEW v_deal_graph_status_summary AS
    SELECT
        funnel_layer,
        motion,
        processing_stage,
        COUNT(*) AS entity_count,
        COALESCE(SUM(acv_usd), 0.0) AS total_acv_usd,
        COALESCE(SUM(recordings_available), 0) AS total_recordings_available,
        COALESCE(SUM(transcripts_pulled), 0) AS total_transcripts_pulled,
        COALESCE(SUM(snippet_count), 0) AS total_snippets,
        MIN(NULLIF(activity_date, '')) AS min_activity_date,
        MAX(NULLIF(activity_date, '')) AS max_activity_date
    FROM deal_graph_processing_status
    GROUP BY funnel_layer, motion, processing_stage;

CREATE VIEW v_touchpoint_evidence AS
        SELECT
            ds.snippet_id,
            ds.deal_slug,
            ds.deal_name,
            ds.deal_id,
            ds.company_id,
            ds.deal_status,
            ds.meeting_key,
            ds.native_call_id,
            ds.snippet_type,
            ds.problem_thread_id,
            ds.problem_family_id,
            ds.ob_code,
            ds.behaviour_layer,
            ds.funded_behaviour,
            ds.speaker,
            ds.speaker_persona_id,
            ds.speaker_contact_id,
            ds.verbatim_quote,
            ds.proof_clearance,
            ds.safe_to_name,
            ds.source_origin,
            ca.channel,
            ca.call_stage,
            ca.account_motion,
            ca.awareness_stage,
            ca.content_maturity,
            ca.kt_stage,
            ca.real_problem_verdict,
            (
                SELECT r.object_type
                FROM records r
                WHERE ds.native_call_id != ''
                  AND r.native_id = ds.native_call_id
                  AND r.object_type IN ('gong_call', 'call', 'meeting', 'activity')
                LIMIT 1
            ) AS native_record_type
        FROM deal_snippets ds
        LEFT JOIN call_assessments ca ON ca.meeting_key = ds.meeting_key AND ds.meeting_key != '';

-- ===========================================================================
-- INDEXES
-- ===========================================================================

CREATE INDEX field_mappings_field ON field_mappings(field_name,object_type);

CREATE INDEX field_mappings_source ON field_mappings(source_id,object_type,field_name);

CREATE INDEX idx_ca_axes ON call_assessments(awareness_stage, content_maturity, kt_stage);

CREATE INDEX idx_ca_call_kind ON call_assessments(call_kind);

CREATE INDEX idx_ca_call_stage ON call_assessments(call_stage);

CREATE INDEX idx_ca_company_id ON call_assessments(company_id);

CREATE INDEX idx_ca_deal_id ON call_assessments(deal_id);

CREATE INDEX idx_ca_native_call_id ON call_assessments(native_call_id);

CREATE INDEX idx_cqg_deal_id ON call_question_grades(deal_id);

CREATE INDEX idx_cqg_meeting_key ON call_question_grades(meeting_key);

CREATE INDEX idx_cqg_native_call_id ON call_question_grades(native_call_id);

CREATE INDEX idx_cqg_objection ON call_question_grades(objection_id);

CREATE INDEX idx_cqg_stage_kind ON call_question_grades(call_stage, exchange_kind);

CREATE INDEX idx_cqg_tg_lv_m ON call_question_grades(tg, lv, m);

CREATE INDEX idx_cqg_vague_family ON call_question_grades(vague_family);

CREATE INDEX idx_deal_snippets_call_kind ON deal_snippets(call_kind);

CREATE INDEX idx_deal_snippets_call_stage ON deal_snippets(call_stage);

CREATE INDEX idx_deal_snippets_company_id ON deal_snippets(company_id);

CREATE INDEX idx_deal_snippets_meeting_key ON deal_snippets(meeting_key);

CREATE INDEX idx_deal_snippets_native_call_id ON deal_snippets(native_call_id);

CREATE INDEX idx_deal_snippets_origin ON deal_snippets(source_origin);

CREATE INDEX idx_deal_snippets_persona ON deal_snippets(speaker_persona_id);

CREATE INDEX idx_deal_snippets_problem_thread ON deal_snippets(problem_thread_id);

CREATE INDEX idx_deal_snippets_safe ON deal_snippets(safe_to_name);

CREATE INDEX idx_deal_snippets_slug ON deal_snippets(deal_slug);

CREATE INDEX idx_deal_snippets_type ON deal_snippets(snippet_type);

CREATE INDEX idx_dgps_deal_id ON deal_graph_processing_status(deal_id);

CREATE INDEX idx_dgps_layer_date ON deal_graph_processing_status(funnel_layer, activity_date DESC);

CREATE INDEX idx_dgps_layer_motion ON deal_graph_processing_status(funnel_layer, motion, processing_stage);

CREATE INDEX idx_dgps_layer_reason ON deal_graph_processing_status(funnel_layer, missing_reason);

CREATE INDEX idx_dgps_layer_stage ON deal_graph_processing_status(funnel_layer, processing_stage);

CREATE INDEX idx_dkm_company_id ON deal_key_map(company_id);

CREATE INDEX idx_mp_contact_id ON meeting_participants(contact_id);

CREATE INDEX idx_mps_deal_slug ON meeting_processing_status(deal_slug);

CREATE INDEX idx_mps_level ON meeting_processing_status(highest_level);

CREATE INDEX idx_mps_start_at ON meeting_processing_status(start_at);

CREATE INDEX links_from_identity ON links(from_type,namespace,from_id);

CREATE INDEX links_relationship ON links(relationship_type);

CREATE INDEX links_source ON links(source_id);

CREATE INDEX links_to_identity ON links(to_type,namespace,to_id);

CREATE INDEX record_identity ON records(object_type,namespace,native_id);

CREATE INDEX seller_meeting_start ON seller_meeting(start);

CREATE INDEX source_plans_assoc_scope_types ON source_plans(json_extract(definition,'$.association_scope.from_type'),json_extract(definition,'$.association_scope.to_type'));

-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "display_name" TEXT,
    "password_hash" TEXT,
    "status" TEXT NOT NULL DEFAULT 'active',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workspaces" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "plan" TEXT NOT NULL DEFAULT 'free',
    "policy_json" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "workspaces_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workspace_members" (
    "workspace_id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "role" TEXT NOT NULL,

    CONSTRAINT "workspace_members_pkey" PRIMARY KEY ("workspace_id","user_id")
);

-- CreateTable
CREATE TABLE "provider_connections" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "provider" TEXT NOT NULL,
    "auth_mode" TEXT NOT NULL,
    "secret_ref" TEXT,
    "status" TEXT NOT NULL DEFAULT 'active',
    "capabilities" JSONB NOT NULL DEFAULT '[]',
    "metadata_json" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "provider_connections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "agent_runs" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "vertical_id" TEXT NOT NULL,
    "agent_id" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'queued',
    "input_json" JSONB NOT NULL,
    "output_json" JSONB,
    "model_trace_id" TEXT,
    "started_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMPTZ,

    CONSTRAINT "agent_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_events" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT,
    "actor_type" TEXT NOT NULL,
    "actor_id" TEXT,
    "event_type" TEXT NOT NULL,
    "resource_type" TEXT,
    "resource_id" TEXT,
    "metadata_json" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "desk_leads" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "business" TEXT NOT NULL,
    "category" TEXT,
    "area" TEXT,
    "source" TEXT,
    "stage" TEXT NOT NULL DEFAULT 'New',
    "contact_name" TEXT,
    "email" TEXT,
    "phone" TEXT,
    "website" TEXT,
    "notes" TEXT,
    "owner_agent" TEXT,
    "opt_out" BOOLEAN NOT NULL DEFAULT false,
    "demoted" BOOLEAN NOT NULL DEFAULT false,
    "email_status" TEXT,
    "escalated" BOOLEAN NOT NULL DEFAULT false,
    "escalation_reason" TEXT,
    "score" INTEGER NOT NULL DEFAULT 0,
    "qualification_json" JSONB NOT NULL DEFAULT '{}',
    "next_action_at" TIMESTAMPTZ,
    "last_contact_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "desk_leads_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "desk_threads" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "lead_id" TEXT,
    "channel" TEXT NOT NULL,
    "subject" TEXT,
    "status" TEXT NOT NULL DEFAULT 'open',
    "last_activity_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "desk_threads_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "desk_messages" (
    "id" TEXT NOT NULL,
    "thread_id" TEXT NOT NULL,
    "direction" TEXT NOT NULL,
    "channel" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "agent_id" TEXT,
    "provider_message_id" TEXT,
    "is_automated" BOOLEAN NOT NULL DEFAULT false,
    "automation_kind" TEXT,
    "automation_reason" TEXT,
    "sent_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "desk_messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "desk_drafts" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "lead_id" TEXT,
    "thread_id" TEXT,
    "channel" TEXT NOT NULL,
    "subject" TEXT,
    "body" TEXT NOT NULL,
    "agent_id" TEXT,
    "kind" TEXT NOT NULL DEFAULT 'new',
    "status" TEXT NOT NULL DEFAULT 'pending',
    "provider_message_id" TEXT,
    "delivery_status" TEXT,
    "auto_sent" BOOLEAN NOT NULL DEFAULT false,
    "reviewed_by" TEXT,
    "reviewed_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "desk_drafts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "desk_closings" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "lead_id" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'collecting_assets',
    "package_key" TEXT NOT NULL DEFAULT 'starter',
    "care_plan" TEXT NOT NULL DEFAULT 'essential',
    "fee" INTEGER,
    "timeline_weeks" TEXT,
    "project_name" TEXT,
    "notes" TEXT,
    "scope_json" JSONB NOT NULL DEFAULT '{}',
    "quote_number" TEXT NOT NULL,
    "agreement_number" TEXT NOT NULL,
    "quote_html" TEXT NOT NULL DEFAULT '',
    "contract_html" TEXT NOT NULL DEFAULT '',
    "portal_token_hash" TEXT,
    "portal_token_issued_at" TIMESTAMPTZ,
    "portal_token_expires_at" TIMESTAMPTZ,
    "scope_confirmed_at" TIMESTAMPTZ,
    "quote_sent_at" TIMESTAMPTZ,
    "contract_sent_at" TIMESTAMPTZ,
    "assets_requested_at" TIMESTAMPTZ,
    "signed_at" TIMESTAMPTZ,
    "signed_by_name" TEXT,
    "signed_by_email" TEXT,
    "signature_json" JSONB NOT NULL DEFAULT '{}',
    "deposit_pct" INTEGER NOT NULL DEFAULT 50,
    "payment_instructions" TEXT,
    "payment_link" TEXT,
    "audit_json" JSONB NOT NULL DEFAULT '[]',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "desk_closings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "desk_campaigns" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "channel" TEXT NOT NULL DEFAULT 'email',
    "status" TEXT NOT NULL DEFAULT 'draft',
    "filters_json" JSONB NOT NULL DEFAULT '{}',
    "sequence_json" JSONB NOT NULL DEFAULT '[]',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "desk_campaigns_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "social_accounts" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "platform" TEXT NOT NULL,
    "handle" TEXT,
    "external_id" TEXT,
    "access_token" TEXT,
    "token_expiry" TIMESTAMPTZ,
    "status" TEXT NOT NULL DEFAULT 'disconnected',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "social_accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "social_posts" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "media_url" TEXT,
    "platforms" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "status" TEXT NOT NULL DEFAULT 'draft',
    "scheduled_at" TIMESTAMPTZ,
    "published_at" TIMESTAMPTZ,
    "results" JSONB NOT NULL DEFAULT '{}',
    "created_by" TEXT,
    "approved_by" TEXT,
    "approved_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "social_posts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workspace_facts" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "source" TEXT,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "workspace_facts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workspace_notes" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "day" DATE NOT NULL,
    "body" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "workspace_notes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "recon_cards" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "card_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "category_group" TEXT,
    "area" TEXT,
    "status" TEXT NOT NULL DEFAULT 'screened',
    "summary" TEXT,
    "offer" TEXT,
    "channel" TEXT,
    "presence" INTEGER NOT NULL DEFAULT 0,
    "reach" INTEGER NOT NULL DEFAULT 0,
    "gap" INTEGER NOT NULL DEFAULT 0,
    "fit" INTEGER NOT NULL DEFAULT 0,
    "value" INTEGER NOT NULL DEFAULT 0,
    "priority" INTEGER NOT NULL DEFAULT 0,
    "opportunity" INTEGER NOT NULL DEFAULT 0,
    "account_fit" INTEGER NOT NULL DEFAULT 0,
    "account_tier" TEXT,
    "contact_quality" INTEGER NOT NULL DEFAULT 0,
    "contact_label" TEXT,
    "confidence" INTEGER NOT NULL DEFAULT 0,
    "card_json" JSONB NOT NULL,
    "observed_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "recon_cards_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "recon_queue_state" (
    "workspace_id" TEXT NOT NULL,
    "inventory_total" INTEGER NOT NULL DEFAULT 0,
    "processed" INTEGER NOT NULL DEFAULT 0,
    "remaining" INTEGER NOT NULL DEFAULT 0,
    "last_batch_size" INTEGER NOT NULL DEFAULT 0,
    "last_run_at" TIMESTAMPTZ,
    "last_error" TEXT,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "recon_queue_state_pkey" PRIMARY KEY ("workspace_id")
);

-- CreateTable
CREATE TABLE "workspace_profiles" (
    "workspace_id" TEXT NOT NULL,
    "company_name" TEXT NOT NULL,
    "website" TEXT,
    "description" TEXT,
    "profile_json" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "workspace_profiles_pkey" PRIMARY KEY ("workspace_id")
);

-- CreateTable
CREATE TABLE "workspace_playbooks" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "template" TEXT,
    "description" TEXT,
    "active" BOOLEAN NOT NULL DEFAULT false,
    "config_json" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "workspace_playbooks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "email_suppressions" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "provider_message_id" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "email_suppressions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "desk_autopilot_policies" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "mode" TEXT NOT NULL DEFAULT 'manual',
    "daily_outreach_cap" INTEGER NOT NULL DEFAULT 10,
    "daily_followup_cap" INTEGER NOT NULL DEFAULT 5,
    "daily_reply_cap" INTEGER NOT NULL DEFAULT 20,
    "canary_outreach_cap" INTEGER NOT NULL DEFAULT 3,
    "canary_followup_cap" INTEGER NOT NULL DEFAULT 2,
    "canary_reply_cap" INTEGER NOT NULL DEFAULT 5,
    "min_opportunity" INTEGER NOT NULL DEFAULT 85,
    "min_confidence" INTEGER NOT NULL DEFAULT 50,
    "min_contact_quality" INTEGER NOT NULL DEFAULT 55,
    "allowed_tiers" TEXT[] DEFAULT ARRAY['core', 'high_ticket_local']::TEXT[],
    "allowed_countries" TEXT[] DEFAULT ARRAY['KE']::TEXT[],
    "auto_follow_ups" BOOLEAN NOT NULL DEFAULT true,
    "quiet_start_hour" INTEGER NOT NULL DEFAULT 21,
    "quiet_end_hour" INTEGER NOT NULL DEFAULT 7,
    "timezone_offset_minutes" INTEGER NOT NULL DEFAULT 180,
    "weekdays_only" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "desk_autopilot_policies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "concept_model_scores" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "task" TEXT NOT NULL,
    "provider" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "ui_ux_score" INTEGER NOT NULL DEFAULT 0,
    "reliability_score" INTEGER NOT NULL DEFAULT 0,
    "accessibility_score" INTEGER NOT NULL DEFAULT 0,
    "performance_score" INTEGER NOT NULL DEFAULT 0,
    "responsiveness_score" INTEGER NOT NULL DEFAULT 0,
    "cost_per_concept" DOUBLE PRECISION,
    "latency_ms" INTEGER,
    "sample_count" INTEGER NOT NULL DEFAULT 0,
    "evaluator_version" TEXT,
    "notes" TEXT,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "concept_model_scores_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "concept_assets" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "lead_id" TEXT,
    "project_id" TEXT,
    "kind" TEXT NOT NULL DEFAULT 'photo',
    "filename" TEXT NOT NULL,
    "mime_type" TEXT NOT NULL DEFAULT 'image/webp',
    "size_bytes" INTEGER NOT NULL,
    "width" INTEGER,
    "height" INTEGER,
    "data" BYTEA NOT NULL,
    "validation_json" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "concept_assets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "concept_projects" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "lead_id" TEXT,
    "business" TEXT NOT NULL,
    "category" TEXT,
    "city" TEXT,
    "title" TEXT NOT NULL,
    "art_direction" TEXT NOT NULL,
    "signature_moment" TEXT NOT NULL,
    "tier" TEXT NOT NULL DEFAULT 'signature',
    "status" TEXT NOT NULL DEFAULT 'draft',
    "share_status" TEXT NOT NULL DEFAULT 'not_shared',
    "brief_json" JSONB NOT NULL DEFAULT '{}',
    "storyboard_json" JSONB NOT NULL DEFAULT '{}',
    "tokens_json" JSONB NOT NULL DEFAULT '{}',
    "copy_json" JSONB NOT NULL DEFAULT '{}',
    "model_routing_json" JSONB NOT NULL DEFAULT '{}',
    "memory_json" JSONB NOT NULL DEFAULT '{}',
    "similarity_json" JSONB NOT NULL DEFAULT '{}',
    "qa_json" JSONB NOT NULL DEFAULT '{}',
    "feedback_json" JSONB NOT NULL DEFAULT '{}',
    "preview_html" TEXT NOT NULL DEFAULT '',
    "share_token_hash" TEXT,
    "share_token_issued_at" TIMESTAMPTZ,
    "share_token_expires_at" TIMESTAMPTZ,
    "approved_at" TIMESTAMPTZ,
    "approved_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "concept_projects_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "concept_revisions" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "project_id" TEXT NOT NULL,
    "version" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "art_direction" TEXT NOT NULL,
    "signature_moment" TEXT NOT NULL,
    "tier" TEXT NOT NULL DEFAULT 'signature',
    "storyboard_json" JSONB NOT NULL DEFAULT '{}',
    "tokens_json" JSONB NOT NULL DEFAULT '{}',
    "copy_json" JSONB NOT NULL DEFAULT '{}',
    "model_routing_json" JSONB NOT NULL DEFAULT '{}',
    "memory_json" JSONB NOT NULL DEFAULT '{}',
    "similarity_json" JSONB NOT NULL DEFAULT '{}',
    "qa_json" JSONB NOT NULL DEFAULT '{}',
    "feedback_json" JSONB NOT NULL DEFAULT '{}',
    "preview_html" TEXT NOT NULL DEFAULT '',
    "instruction" TEXT,
    "reason" TEXT,
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "concept_revisions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ai_providers" (
    "id" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "category" TEXT NOT NULL DEFAULT 'candidate',
    "base_url" TEXT,
    "docs_url" TEXT,
    "discovery_method" TEXT NOT NULL DEFAULT 'openai_models',
    "requires_api_key" BOOLEAN NOT NULL DEFAULT true,
    "configured" BOOLEAN NOT NULL DEFAULT false,
    "status" TEXT NOT NULL DEFAULT 'candidate',
    "free_access_summary" TEXT,
    "last_discovered_at" TIMESTAMPTZ,
    "last_health_at" TIMESTAMPTZ,
    "last_error" TEXT,
    "metadata_json" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "ai_providers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ai_model_endpoints" (
    "id" TEXT NOT NULL,
    "provider_key" TEXT NOT NULL,
    "model_id" TEXT NOT NULL,
    "canonical_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "family" TEXT,
    "open_weight" BOOLEAN,
    "context_window" INTEGER,
    "max_output_tokens" INTEGER,
    "input_modalities" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "output_modalities" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "capabilities" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "pricing_json" JSONB NOT NULL DEFAULT '{}',
    "free_access_type" TEXT NOT NULL DEFAULT 'unknown',
    "parameters_total" DOUBLE PRECISION,
    "parameters_active" DOUBLE PRECISION,
    "architecture" TEXT,
    "license" TEXT,
    "weight_source_url" TEXT,
    "weight_spec_json" JSONB NOT NULL DEFAULT '{}',
    "rate_limits_json" JSONB NOT NULL DEFAULT '{}',
    "status" TEXT NOT NULL DEFAULT 'unverified',
    "verification_json" JSONB NOT NULL DEFAULT '{}',
    "active" BOOLEAN NOT NULL DEFAULT true,
    "last_seen_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_verified_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "ai_model_endpoints_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ai_provider_health_checks" (
    "id" TEXT NOT NULL,
    "provider_key" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "latency_ms" INTEGER,
    "http_status" INTEGER,
    "model_count" INTEGER NOT NULL DEFAULT 0,
    "error" TEXT,
    "checked_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "details_json" JSONB NOT NULL DEFAULT '{}',

    CONSTRAINT "ai_provider_health_checks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "model_benchmark_runs" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "task" TEXT NOT NULL,
    "provider_key" TEXT NOT NULL,
    "model_id" TEXT NOT NULL,
    "suite_version" TEXT NOT NULL DEFAULT 'medyspace-ui-v1',
    "status" TEXT NOT NULL DEFAULT 'completed',
    "scores_json" JSONB NOT NULL DEFAULT '{}',
    "overall_score" DOUBLE PRECISION,
    "latency_ms" INTEGER,
    "critical_failure" BOOLEAN NOT NULL DEFAULT false,
    "error" TEXT,
    "metadata_json" JSONB NOT NULL DEFAULT '{}',
    "started_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMPTZ,

    CONSTRAINT "model_benchmark_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "model_rankings" (
    "id" TEXT NOT NULL,
    "workspace_id" TEXT NOT NULL,
    "task" TEXT NOT NULL,
    "provider_key" TEXT NOT NULL,
    "model_id" TEXT NOT NULL,
    "rank" INTEGER NOT NULL,
    "overall_score" DOUBLE PRECISION NOT NULL,
    "confidence_low" DOUBLE PRECISION NOT NULL,
    "confidence_high" DOUBLE PRECISION NOT NULL,
    "provisional" BOOLEAN NOT NULL DEFAULT true,
    "eligible" BOOLEAN NOT NULL DEFAULT true,
    "sample_count" INTEGER NOT NULL DEFAULT 0,
    "failures" INTEGER NOT NULL DEFAULT 0,
    "explanation_json" JSONB NOT NULL DEFAULT '{}',
    "computed_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "model_rankings_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "workspace_members_user_id_idx" ON "workspace_members"("user_id");

-- CreateIndex
CREATE INDEX "provider_connections_workspace_id_created_at_idx" ON "provider_connections"("workspace_id", "created_at");

-- CreateIndex
CREATE INDEX "agent_runs_status_started_at_idx" ON "agent_runs"("status", "started_at");

-- CreateIndex
CREATE INDEX "audit_events_workspace_id_created_at_idx" ON "audit_events"("workspace_id", "created_at");

-- CreateIndex
CREATE INDEX "desk_leads_workspace_id_stage_idx" ON "desk_leads"("workspace_id", "stage");

-- CreateIndex
CREATE INDEX "desk_leads_workspace_id_created_at_idx" ON "desk_leads"("workspace_id", "created_at");

-- CreateIndex
CREATE INDEX "desk_leads_workspace_id_next_action_at_idx" ON "desk_leads"("workspace_id", "next_action_at");

-- CreateIndex
CREATE INDEX "desk_threads_workspace_id_last_activity_at_idx" ON "desk_threads"("workspace_id", "last_activity_at");

-- CreateIndex
CREATE INDEX "desk_threads_lead_id_idx" ON "desk_threads"("lead_id");

-- CreateIndex
CREATE UNIQUE INDEX "desk_messages_provider_message_id_key" ON "desk_messages"("provider_message_id");

-- CreateIndex
CREATE INDEX "desk_messages_thread_id_sent_at_idx" ON "desk_messages"("thread_id", "sent_at");

-- CreateIndex
CREATE INDEX "desk_drafts_workspace_id_status_idx" ON "desk_drafts"("workspace_id", "status");

-- CreateIndex
CREATE INDEX "desk_drafts_workspace_id_created_at_idx" ON "desk_drafts"("workspace_id", "created_at");

-- CreateIndex
CREATE INDEX "desk_drafts_provider_message_id_idx" ON "desk_drafts"("provider_message_id");

-- CreateIndex
CREATE INDEX "desk_closings_workspace_id_status_idx" ON "desk_closings"("workspace_id", "status");

-- CreateIndex
CREATE INDEX "desk_closings_portal_token_hash_idx" ON "desk_closings"("portal_token_hash");

-- CreateIndex
CREATE UNIQUE INDEX "desk_closings_workspace_id_lead_id_key" ON "desk_closings"("workspace_id", "lead_id");

-- CreateIndex
CREATE INDEX "desk_campaigns_workspace_id_status_idx" ON "desk_campaigns"("workspace_id", "status");

-- CreateIndex
CREATE INDEX "social_accounts_workspace_id_idx" ON "social_accounts"("workspace_id");

-- CreateIndex
CREATE UNIQUE INDEX "social_accounts_workspace_id_platform_handle_key" ON "social_accounts"("workspace_id", "platform", "handle");

-- CreateIndex
CREATE INDEX "social_posts_workspace_id_status_idx" ON "social_posts"("workspace_id", "status");

-- CreateIndex
CREATE INDEX "social_posts_status_scheduled_at_idx" ON "social_posts"("status", "scheduled_at");

-- CreateIndex
CREATE INDEX "workspace_facts_workspace_id_kind_idx" ON "workspace_facts"("workspace_id", "kind");

-- CreateIndex
CREATE UNIQUE INDEX "workspace_facts_workspace_id_kind_title_key" ON "workspace_facts"("workspace_id", "kind", "title");

-- CreateIndex
CREATE UNIQUE INDEX "workspace_notes_workspace_id_day_key" ON "workspace_notes"("workspace_id", "day");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_priority_idx" ON "recon_cards"("workspace_id", "priority");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_opportunity_idx" ON "recon_cards"("workspace_id", "opportunity");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_fit_idx" ON "recon_cards"("workspace_id", "fit");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_account_fit_idx" ON "recon_cards"("workspace_id", "account_fit");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_account_tier_idx" ON "recon_cards"("workspace_id", "account_tier");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_contact_quality_idx" ON "recon_cards"("workspace_id", "contact_quality");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_category_group_idx" ON "recon_cards"("workspace_id", "category_group");

-- CreateIndex
CREATE INDEX "recon_cards_workspace_id_updated_at_idx" ON "recon_cards"("workspace_id", "updated_at");

-- CreateIndex
CREATE UNIQUE INDEX "recon_cards_workspace_id_card_id_key" ON "recon_cards"("workspace_id", "card_id");

-- CreateIndex
CREATE INDEX "workspace_playbooks_workspace_id_active_idx" ON "workspace_playbooks"("workspace_id", "active");

-- CreateIndex
CREATE UNIQUE INDEX "workspace_playbooks_workspace_id_name_key" ON "workspace_playbooks"("workspace_id", "name");

-- CreateIndex
CREATE INDEX "email_suppressions_workspace_id_idx" ON "email_suppressions"("workspace_id");

-- CreateIndex
CREATE UNIQUE INDEX "email_suppressions_workspace_id_email_key" ON "email_suppressions"("workspace_id", "email");

-- CreateIndex
CREATE UNIQUE INDEX "desk_autopilot_policies_workspace_id_key" ON "desk_autopilot_policies"("workspace_id");

-- CreateIndex
CREATE INDEX "concept_model_scores_workspace_id_task_ui_ux_score_idx" ON "concept_model_scores"("workspace_id", "task", "ui_ux_score");

-- CreateIndex
CREATE UNIQUE INDEX "concept_model_scores_workspace_id_task_provider_model_key" ON "concept_model_scores"("workspace_id", "task", "provider", "model");

-- CreateIndex
CREATE INDEX "concept_assets_workspace_id_lead_id_idx" ON "concept_assets"("workspace_id", "lead_id");

-- CreateIndex
CREATE INDEX "concept_assets_workspace_id_created_at_idx" ON "concept_assets"("workspace_id", "created_at");

-- CreateIndex
CREATE INDEX "concept_projects_workspace_id_created_at_idx" ON "concept_projects"("workspace_id", "created_at");

-- CreateIndex
CREATE INDEX "concept_projects_workspace_id_lead_id_idx" ON "concept_projects"("workspace_id", "lead_id");

-- CreateIndex
CREATE INDEX "concept_projects_workspace_id_category_idx" ON "concept_projects"("workspace_id", "category");

-- CreateIndex
CREATE INDEX "concept_projects_share_token_hash_idx" ON "concept_projects"("share_token_hash");

-- CreateIndex
CREATE INDEX "concept_revisions_workspace_id_project_id_idx" ON "concept_revisions"("workspace_id", "project_id");

-- CreateIndex
CREATE UNIQUE INDEX "concept_revisions_project_id_version_key" ON "concept_revisions"("project_id", "version");

-- CreateIndex
CREATE UNIQUE INDEX "ai_providers_key_key" ON "ai_providers"("key");

-- CreateIndex
CREATE INDEX "ai_model_endpoints_canonical_id_idx" ON "ai_model_endpoints"("canonical_id");

-- CreateIndex
CREATE INDEX "ai_model_endpoints_free_access_type_idx" ON "ai_model_endpoints"("free_access_type");

-- CreateIndex
CREATE INDEX "ai_model_endpoints_status_idx" ON "ai_model_endpoints"("status");

-- CreateIndex
CREATE UNIQUE INDEX "ai_model_endpoints_provider_key_model_id_key" ON "ai_model_endpoints"("provider_key", "model_id");

-- CreateIndex
CREATE INDEX "ai_provider_health_checks_provider_key_checked_at_idx" ON "ai_provider_health_checks"("provider_key", "checked_at");

-- CreateIndex
CREATE INDEX "model_benchmark_runs_workspace_id_task_provider_key_model_i_idx" ON "model_benchmark_runs"("workspace_id", "task", "provider_key", "model_id");

-- CreateIndex
CREATE INDEX "model_rankings_workspace_id_task_rank_idx" ON "model_rankings"("workspace_id", "task", "rank");

-- CreateIndex
CREATE UNIQUE INDEX "model_rankings_workspace_id_task_provider_key_model_id_key" ON "model_rankings"("workspace_id", "task", "provider_key", "model_id");

-- AddForeignKey
ALTER TABLE "desk_threads" ADD CONSTRAINT "desk_threads_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "desk_leads"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "desk_messages" ADD CONSTRAINT "desk_messages_thread_id_fkey" FOREIGN KEY ("thread_id") REFERENCES "desk_threads"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "desk_drafts" ADD CONSTRAINT "desk_drafts_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "desk_leads"("id") ON DELETE SET NULL ON UPDATE CASCADE;


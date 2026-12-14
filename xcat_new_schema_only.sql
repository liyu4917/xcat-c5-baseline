--
-- PostgreSQL database dump
--

\restrict c6zO1GEuPOl65ezsl1j0gtTCDETpyEtY6SheTRTerWnu6lvcxxgudLSfwH9RLvF

-- Dumped from database version 16.16 (Debian 16.16-1.pgdg13+1)
-- Dumped by pg_dump version 16.16 (Debian 16.16-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: f3_credential_issues_append_only(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.f3_credential_issues_append_only() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
  BEGIN
    RAISE EXCEPTION 'f3_credential_issues is append-only: % forbidden', TG_OP;
  END;
  $$;


--
-- Name: reject_payment_append_only_mutation(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.reject_payment_append_only_mutation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
        BEGIN
            RAISE EXCEPTION 'payment evidence/audit table is append-only';
        END;
        $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: account_position_snapshots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.account_position_snapshots (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    subscription_id character varying(64),
    mapping_id character varying(96) NOT NULL,
    source_key character varying(64) NOT NULL,
    from_account character varying(64) NOT NULL,
    broker_server character varying(128),
    seq integer NOT NULL,
    position_count integer DEFAULT 0 NOT NULL,
    position_volume numeric(20,4) DEFAULT 0 NOT NULL,
    connection_status character varying(12) DEFAULT 'unknown'::character varying NOT NULL,
    snapshot_at timestamp with time zone NOT NULL,
    received_at timestamp with time zone DEFAULT now() NOT NULL,
    note character varying(200),
    CONSTRAINT ck_pos_snapshot_conn CHECK (((connection_status)::text = ANY (ARRAY[('online'::character varying)::text, ('offline'::character varying)::text, ('unknown'::character varying)::text]))),
    CONSTRAINT ck_pos_snapshot_count CHECK ((position_count >= 0)),
    CONSTRAINT ck_pos_snapshot_seq CHECK ((seq >= 0)),
    CONSTRAINT ck_pos_snapshot_volume CHECK ((position_volume >= (0)::numeric))
);


--
-- Name: activation_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activation_events (
    id uuid NOT NULL,
    activation_id character varying(96) NOT NULL,
    order_id character varying(64) NOT NULL,
    user_id uuid NOT NULL,
    source_key character varying(64) NOT NULL,
    from_account character varying(64) NOT NULL,
    broker_server character varying(128),
    jwt_user_id uuid NOT NULL,
    nonce character varying(96),
    status character varying(16) DEFAULT 'settled'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: activation_nonces; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activation_nonces (
    id uuid NOT NULL,
    nonce character varying(96) NOT NULL,
    user_id uuid NOT NULL,
    order_id character varying(64) NOT NULL,
    source_key character varying(64) NOT NULL,
    from_account character varying(64) NOT NULL,
    broker_server character varying(128),
    expires_at timestamp with time zone NOT NULL,
    consumed character varying(1) DEFAULT '0'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: admin_actions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_actions (
    id uuid NOT NULL,
    admin_id uuid NOT NULL,
    action_type character varying(32) NOT NULL,
    target_type character varying(32),
    target_id uuid,
    payload jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    ip_address inet
);


--
-- Name: admin_users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_users (
    id uuid NOT NULL,
    username character varying(64) NOT NULL,
    password_hash character varying(128) NOT NULL,
    status character varying(16) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    role character varying(16) DEFAULT 'operator'::character varying NOT NULL,
    CONSTRAINT ck_admin_users_role CHECK (((role)::text = ANY (ARRAY[('super_admin'::character varying)::text, ('operator'::character varying)::text, ('finance'::character varying)::text])))
);


--
-- Name: agent_commissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.agent_commissions (
    id uuid NOT NULL,
    agent_id uuid NOT NULL,
    invited_user_id uuid NOT NULL,
    order_id character varying(64) NOT NULL,
    amount_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    rate numeric(5,4) DEFAULT 0.1000 NOT NULL,
    status character varying(16) DEFAULT 'pending'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: agent_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.agent_profiles (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    level character varying(16) DEFAULT 'normal'::character varying NOT NULL,
    commission_rate numeric(5,4) DEFAULT 0.1000 NOT NULL,
    status character varying(16) DEFAULT 'active'::character varying NOT NULL,
    joined_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: broker_account_identities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.broker_account_identities (
    id uuid NOT NULL,
    broker_server character varying(128) NOT NULL,
    trading_login character varying(64) NOT NULL,
    verified_user_id uuid NOT NULL,
    verified_name_enc text,
    verification_status character varying(16) DEFAULT 'pending'::character varying NOT NULL,
    verified_at timestamp with time zone,
    verified_by_admin_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: f3_credential_issues; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.f3_credential_issues (
    id uuid NOT NULL,
    outcome character varying(16) NOT NULL,
    admin_id uuid NOT NULL,
    role character varying(16) NOT NULL,
    worker_id character varying(128),
    fault_event_id character varying(128),
    jti character varying(64),
    kid character varying(64),
    issued_at_ms bigint,
    expires_at_ms bigint,
    deny_reason character varying(200),
    ip_address character varying(64),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    order_type character varying(8) NOT NULL,
    target_id uuid,
    price_usdt numeric(18,2) NOT NULL,
    status character varying(16) NOT NULL,
    payment_callback_id character varying(128),
    provider_id uuid,
    provider_protocol_version integer,
    agreement_snapshot_ref bigint,
    agreement_snapshot jsonb,
    agreement_snapshot_hash character(64),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    paid_at timestamp with time zone,
    plan_id bigint,
    order_no character varying(64) NOT NULL,
    note text,
    plan_snapshot jsonb,
    plan_snapshot_hash character(64),
    CONSTRAINT ck_orders_target_exclusive CHECK (((((order_type)::text = 'plan'::text) AND (plan_id IS NOT NULL) AND (target_id IS NULL)) OR (((order_type)::text = 'signal'::text) AND (plan_id IS NULL) AND (target_id IS NOT NULL)))),
    CONSTRAINT ck_provider_snapshot_complete CHECK ((((provider_id IS NULL) AND (provider_protocol_version IS NULL) AND (agreement_snapshot_ref IS NULL) AND (agreement_snapshot IS NULL) AND (agreement_snapshot_hash IS NULL)) OR ((provider_id IS NOT NULL) AND (provider_protocol_version IS NOT NULL) AND (agreement_snapshot_ref IS NOT NULL) AND (agreement_snapshot IS NOT NULL) AND (agreement_snapshot_hash IS NOT NULL)))),
    CONSTRAINT orders_order_type_check CHECK (((order_type)::text = ANY ((ARRAY['plan'::character varying, 'signal'::character varying])::text[]))),
    CONSTRAINT orders_price_usdt_check CHECK ((price_usdt >= (0)::numeric)),
    CONSTRAINT orders_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'paid'::character varying, 'refunded'::character varying, 'payment_revoked'::character varying])::text[])))
);


--
-- Name: payment_address_cursors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_address_cursors (
    wallet_key character varying(64) NOT NULL,
    derivation_path character varying(128) NOT NULL,
    next_index bigint DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_payment_address_cursors_derivation_path CHECK (((derivation_path)::text = 'm/44''/60''/0''/0'::text)),
    CONSTRAINT ck_payment_address_cursors_next_index CHECK (((next_index >= 0) AND (next_index <= '2147483648'::bigint))),
    CONSTRAINT ck_payment_address_cursors_wallet_key CHECK (((wallet_key)::text ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$'::text))
);


--
-- Name: payment_gas_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_gas_jobs (
    id uuid NOT NULL,
    payment_intent_id uuid NOT NULL,
    sweep_job_id uuid,
    chain_id bigint NOT NULL,
    receive_address character varying(42) NOT NULL,
    amount_wei numeric(78,0) NOT NULL,
    idempotency_key character varying(128) NOT NULL,
    status character varying(20) DEFAULT 'queued'::character varying NOT NULL,
    tx_hash character varying(66),
    attempt_count integer DEFAULT 0 NOT NULL,
    sender_address character varying(42),
    nonce bigint,
    intent_version integer DEFAULT 1 NOT NULL,
    intent_hash character(64),
    transaction_intent jsonb,
    fee_limit_wei numeric(78,0),
    next_attempt_at timestamp with time zone,
    locked_by character varying(128),
    locked_until timestamp with time zone,
    lease_generation bigint DEFAULT 0 NOT NULL,
    last_error_code character varying(64),
    last_error_at timestamp with time zone,
    broadcast_at timestamp with time zone,
    confirmed_block_number bigint,
    confirmed_block_hash character varying(66),
    confirmed_at timestamp with time zone,
    completed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_payment_gas_jobs_amount CHECK ((amount_wei > (0)::numeric)),
    CONSTRAINT ck_payment_gas_jobs_attempt_count CHECK ((attempt_count >= 0)),
    CONSTRAINT ck_payment_gas_jobs_chain_id CHECK ((chain_id > 0)),
    CONSTRAINT ck_payment_gas_jobs_confirmed_hash CHECK (((confirmed_block_hash IS NULL) OR ((confirmed_block_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text))),
    CONSTRAINT ck_payment_gas_jobs_intent_version CHECK ((intent_version > 0)),
    CONSTRAINT ck_payment_gas_jobs_lease_generation CHECK ((lease_generation >= 0)),
    CONSTRAINT ck_payment_gas_jobs_nonce CHECK (((nonce IS NULL) OR (nonce >= 0))),
    CONSTRAINT ck_payment_gas_jobs_receiver CHECK (((receive_address)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT ck_payment_gas_jobs_sender CHECK (((sender_address IS NULL) OR ((sender_address)::text ~ '^0x[a-fA-F0-9]{40}$'::text))),
    CONSTRAINT ck_payment_gas_jobs_tx_hash CHECK (((tx_hash IS NULL) OR ((tx_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text)))
);


--
-- Name: payment_intents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_intents (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    user_id uuid NOT NULL,
    wallet_key character varying(64) NOT NULL,
    derivation_path character varying(128) NOT NULL,
    derivation_index bigint NOT NULL,
    chain_id bigint NOT NULL,
    token_contract character varying(42) NOT NULL,
    token_symbol character varying(16) NOT NULL,
    token_decimals integer NOT NULL,
    receive_address character varying(42) NOT NULL,
    expected_amount_atomic numeric(78,0) NOT NULL,
    received_amount_atomic numeric(78,0) DEFAULT 0 NOT NULL,
    status character varying(24) DEFAULT 'created'::character varying NOT NULL,
    required_confirmations integer NOT NULL,
    current_confirmations integer DEFAULT 0 NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    confirmed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    scan_from_block bigint DEFAULT 0 NOT NULL,
    scan_through_block bigint,
    CONSTRAINT ck_payment_intents_chain_id CHECK ((chain_id > 0)),
    CONSTRAINT ck_payment_intents_current_confirmations CHECK ((current_confirmations >= 0)),
    CONSTRAINT ck_payment_intents_derivation_index CHECK (((derivation_index >= 0) AND (derivation_index <= 2147483647))),
    CONSTRAINT ck_payment_intents_derivation_path CHECK (((derivation_path)::text = 'm/44''/60''/0''/0'::text)),
    CONSTRAINT ck_payment_intents_expected_amount CHECK ((expected_amount_atomic > (0)::numeric)),
    CONSTRAINT ck_payment_intents_receive_address CHECK (((receive_address)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT ck_payment_intents_received_amount CHECK ((received_amount_atomic >= (0)::numeric)),
    CONSTRAINT ck_payment_intents_required_confirmations CHECK ((required_confirmations > 0)),
    CONSTRAINT ck_payment_intents_scan_progress CHECK (((scan_through_block IS NULL) OR (scan_through_block >= scan_from_block))),
    CONSTRAINT ck_payment_intents_status CHECK (((status)::text = ANY ((ARRAY['created'::character varying, 'broadcasting'::character varying, 'confirming'::character varying, 'paid'::character varying, 'underpaid'::character varying, 'overpaid_review'::character varying, 'expired'::character varying, 'reorged'::character varying, 'rejected'::character varying])::text[]))),
    CONSTRAINT ck_payment_intents_token_contract CHECK (((token_contract)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT ck_payment_intents_token_decimals CHECK (((token_decimals >= 0) AND (token_decimals <= 36))),
    CONSTRAINT ck_payment_intents_wallet_key CHECK (((wallet_key)::text ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$'::text))
);


--
-- Name: payment_operation_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_operation_events (
    id bigint NOT NULL,
    operation_type character varying(16) NOT NULL,
    operation_id uuid NOT NULL,
    old_status character varying(20),
    new_status character varying(20) NOT NULL,
    actor character varying(64) NOT NULL,
    reason text,
    evidence jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_payment_operation_events_type CHECK (((operation_type)::text = ANY ((ARRAY['gas'::character varying, 'sweep'::character varying])::text[])))
);


--
-- Name: payment_operation_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payment_operation_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payment_operation_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payment_operation_events_id_seq OWNED BY public.payment_operation_events.id;


--
-- Name: payment_scan_checkpoints; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_scan_checkpoints (
    chain_id bigint NOT NULL,
    token_contract character varying(42) NOT NULL,
    block_number bigint NOT NULL,
    block_hash character varying(66) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT payment_scan_checkpoints_block_hash_check CHECK (((block_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text)),
    CONSTRAINT payment_scan_checkpoints_block_number_check CHECK ((block_number >= 0)),
    CONSTRAINT payment_scan_checkpoints_chain_id_check CHECK ((chain_id > 0)),
    CONSTRAINT payment_scan_checkpoints_token_contract_check CHECK (((token_contract)::text ~ '^0x[a-fA-F0-9]{40}$'::text))
);


--
-- Name: payment_scan_cursors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_scan_cursors (
    chain_id bigint NOT NULL,
    token_contract character varying(42) NOT NULL,
    last_scanned_block bigint NOT NULL,
    last_scanned_block_hash character varying(66),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT payment_scan_cursors_chain_id_check CHECK ((chain_id > 0)),
    CONSTRAINT payment_scan_cursors_last_scanned_block_check CHECK ((last_scanned_block >= 0)),
    CONSTRAINT payment_scan_cursors_last_scanned_block_hash_check CHECK (((last_scanned_block_hash IS NULL) OR ((last_scanned_block_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text))),
    CONSTRAINT payment_scan_cursors_token_contract_check CHECK (((token_contract)::text ~ '^0x[a-fA-F0-9]{40}$'::text))
);


--
-- Name: payment_scan_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_scan_events (
    id bigint NOT NULL,
    chain_id bigint NOT NULL,
    token_contract character varying(42) NOT NULL,
    event_type character varying(32) NOT NULL,
    block_number bigint,
    details jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT payment_scan_events_block_number_check CHECK (((block_number IS NULL) OR (block_number >= 0))),
    CONSTRAINT payment_scan_events_chain_id_check CHECK ((chain_id > 0)),
    CONSTRAINT payment_scan_events_event_type_check CHECK (((event_type)::text = ANY ((ARRAY['scanner_started'::character varying, 'scanner_completed'::character varying, 'reorg_detected'::character varying, 'deep_reorg_pause'::character varying, 'deep_reorg_resolved'::character varying, 'rpc_error'::character varying, 'range_retry'::character varying])::text[]))),
    CONSTRAINT payment_scan_events_token_contract_check CHECK (((token_contract)::text ~ '^0x[a-fA-F0-9]{40}$'::text))
);


--
-- Name: payment_scan_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payment_scan_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payment_scan_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payment_scan_events_id_seq OWNED BY public.payment_scan_events.id;


--
-- Name: payment_scan_resolutions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_scan_resolutions (
    id uuid NOT NULL,
    pause_event_id bigint NOT NULL,
    admin_action_id uuid NOT NULL,
    admin_user_id uuid NOT NULL,
    admin_role character varying(16) NOT NULL,
    common_ancestor_block bigint NOT NULL,
    common_ancestor_hash character varying(66) NOT NULL,
    verified_head_block bigint NOT NULL,
    verified_head_hash character varying(66) NOT NULL,
    resolution_reason character varying(1000) NOT NULL,
    evidence_reference character varying(512) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT payment_scan_resolutions_admin_role_check CHECK (((admin_role)::text = 'super_admin'::text)),
    CONSTRAINT payment_scan_resolutions_check CHECK ((verified_head_block >= common_ancestor_block)),
    CONSTRAINT payment_scan_resolutions_common_ancestor_block_check CHECK ((common_ancestor_block >= 0)),
    CONSTRAINT payment_scan_resolutions_common_ancestor_hash_check CHECK (((common_ancestor_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text)),
    CONSTRAINT payment_scan_resolutions_evidence_reference_check CHECK ((length(btrim((evidence_reference)::text)) > 0)),
    CONSTRAINT payment_scan_resolutions_resolution_reason_check CHECK ((length(btrim((resolution_reason)::text)) >= 20)),
    CONSTRAINT payment_scan_resolutions_verified_head_hash_check CHECK (((verified_head_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text))
);


--
-- Name: payment_status_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_status_events (
    id bigint NOT NULL,
    payment_intent_id uuid NOT NULL,
    old_status character varying(24),
    new_status character varying(24) NOT NULL,
    actor character varying(64) NOT NULL,
    reason text,
    evidence jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: payment_status_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payment_status_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payment_status_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payment_status_events_id_seq OWNED BY public.payment_status_events.id;


--
-- Name: payment_sweep_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_sweep_jobs (
    id uuid NOT NULL,
    payment_intent_id uuid NOT NULL,
    chain_id bigint NOT NULL,
    token_contract character varying(42) NOT NULL,
    from_address character varying(42) NOT NULL,
    to_address character varying(42) NOT NULL,
    amount_atomic numeric(78,0) NOT NULL,
    idempotency_key character varying(128) NOT NULL,
    status character varying(20) DEFAULT 'queued'::character varying NOT NULL,
    tx_hash character varying(66),
    attempt_count integer DEFAULT 0 NOT NULL,
    nonce bigint,
    intent_version integer DEFAULT 1 NOT NULL,
    intent_hash character(64),
    transaction_intent jsonb,
    fee_limit_wei numeric(78,0),
    next_attempt_at timestamp with time zone,
    locked_by character varying(128),
    locked_until timestamp with time zone,
    lease_generation bigint DEFAULT 0 NOT NULL,
    last_error_code character varying(64),
    last_error_at timestamp with time zone,
    broadcast_at timestamp with time zone,
    receipt_status smallint,
    confirmed_block_number bigint,
    confirmed_block_hash character varying(66),
    confirmed_at timestamp with time zone,
    completed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_payment_sweep_jobs_amount CHECK ((amount_atomic > (0)::numeric)),
    CONSTRAINT ck_payment_sweep_jobs_attempt_count CHECK ((attempt_count >= 0)),
    CONSTRAINT ck_payment_sweep_jobs_chain_id CHECK ((chain_id > 0)),
    CONSTRAINT ck_payment_sweep_jobs_confirmed_hash CHECK (((confirmed_block_hash IS NULL) OR ((confirmed_block_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text))),
    CONSTRAINT ck_payment_sweep_jobs_intent_version CHECK ((intent_version > 0)),
    CONSTRAINT ck_payment_sweep_jobs_lease_generation CHECK ((lease_generation >= 0)),
    CONSTRAINT ck_payment_sweep_jobs_nonce CHECK (((nonce IS NULL) OR (nonce >= 0))),
    CONSTRAINT ck_payment_sweep_jobs_receiver CHECK (((to_address)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT ck_payment_sweep_jobs_sender CHECK (((from_address)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT ck_payment_sweep_jobs_tx_hash CHECK (((tx_hash IS NULL) OR ((tx_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text)))
);


--
-- Name: payment_transfers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_transfers (
    id bigint NOT NULL,
    payment_intent_id uuid NOT NULL,
    chain_id bigint NOT NULL,
    tx_hash character varying(66) NOT NULL,
    log_index bigint NOT NULL,
    token_contract character varying(42) NOT NULL,
    from_address character varying(42) NOT NULL,
    to_address character varying(42) NOT NULL,
    amount_atomic numeric(78,0) NOT NULL,
    block_number bigint NOT NULL,
    block_hash character varying(66) NOT NULL,
    block_timestamp timestamp with time zone,
    receipt_status smallint NOT NULL,
    confirmations integer DEFAULT 0 NOT NULL,
    transfer_status character varying(16) DEFAULT 'observed'::character varying NOT NULL,
    observed_at timestamp with time zone DEFAULT now() NOT NULL,
    confirmed_at timestamp with time zone,
    reorged_at timestamp with time zone,
    CONSTRAINT payment_transfers_amount_atomic_check CHECK ((amount_atomic > (0)::numeric)),
    CONSTRAINT payment_transfers_block_hash_check CHECK (((block_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text)),
    CONSTRAINT payment_transfers_block_number_check CHECK ((block_number >= 0)),
    CONSTRAINT payment_transfers_block_timestamp_check CHECK (((block_timestamp IS NULL) OR (block_timestamp >= '2017-01-01 00:00:00+00'::timestamp with time zone))),
    CONSTRAINT payment_transfers_chain_id_check CHECK ((chain_id > 0)),
    CONSTRAINT payment_transfers_confirmations_check CHECK ((confirmations >= 0)),
    CONSTRAINT payment_transfers_from_address_check CHECK (((from_address)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT payment_transfers_log_index_check CHECK ((log_index >= 0)),
    CONSTRAINT payment_transfers_receipt_status_check CHECK ((receipt_status = 1)),
    CONSTRAINT payment_transfers_to_address_check CHECK (((to_address)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT payment_transfers_token_contract_check CHECK (((token_contract)::text ~ '^0x[a-fA-F0-9]{40}$'::text)),
    CONSTRAINT payment_transfers_transfer_status_check CHECK (((transfer_status)::text = ANY ((ARRAY['observed'::character varying, 'confirming'::character varying, 'confirmed'::character varying, 'reorged'::character varying, 'rejected'::character varying])::text[]))),
    CONSTRAINT payment_transfers_tx_hash_check CHECK (((tx_hash)::text ~ '^0x[a-fA-F0-9]{64}$'::text))
);


--
-- Name: payment_transfers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payment_transfers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payment_transfers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payment_transfers_id_seq OWNED BY public.payment_transfers.id;


--
-- Name: plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans (
    id bigint NOT NULL,
    code character varying(64) NOT NULL,
    name character varying(128) NOT NULL,
    price_usdt numeric(18,2) NOT NULL,
    quota_accounts integer DEFAULT 0 NOT NULL,
    quota_sources integer DEFAULT 0 NOT NULL,
    is_listed boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    duration_days integer NOT NULL,
    quota_devices integer DEFAULT 0 NOT NULL,
    CONSTRAINT ck_plans_duration_days CHECK ((duration_days > 0)),
    CONSTRAINT ck_plans_quota_devices CHECK ((quota_devices >= 0)),
    CONSTRAINT plans_price_usdt_check CHECK ((price_usdt >= (0)::numeric)),
    CONSTRAINT plans_quota_accounts_check CHECK ((quota_accounts >= 0)),
    CONSTRAINT plans_quota_sources_check CHECK ((quota_sources >= 0))
);


--
-- Name: plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_id_seq OWNED BY public.plans.id;


--
-- Name: promotion_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotion_versions (
    id uuid NOT NULL,
    source_key character varying(64) NOT NULL,
    version integer NOT NULL,
    price_usdt numeric(18,2) NOT NULL,
    discount_rate numeric(5,4) DEFAULT 0 NOT NULL,
    is_free character varying(1) DEFAULT '0'::character varying NOT NULL,
    lock_months integer,
    status character varying(16) DEFAULT 'active'::character varying NOT NULL,
    announced_delist_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_promo_discount CHECK (((discount_rate >= (0)::numeric) AND (discount_rate <= (1)::numeric)))
);


--
-- Name: risk_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.risk_events (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    order_id character varying(64),
    event_type character varying(32) NOT NULL,
    score integer DEFAULT 0 NOT NULL,
    detail_json text,
    status character varying(16) DEFAULT 'open'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_risk_score CHECK (((score >= 0) AND (score <= 100)))
);


--
-- Name: settlement_config_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settlement_config_versions (
    id uuid NOT NULL,
    version integer NOT NULL,
    agent_rate numeric(5,4) DEFAULT 0.2000 NOT NULL,
    provider_rate numeric(5,4) DEFAULT 0.2000 NOT NULL,
    rebate_cap numeric(5,4) DEFAULT 1.0000 NOT NULL,
    effective_from timestamp with time zone DEFAULT now() NOT NULL,
    created_by_admin_id uuid,
    note character varying(200),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_scv_agent_rate CHECK (((agent_rate >= (0)::numeric) AND (agent_rate <= (1)::numeric))),
    CONSTRAINT ck_scv_provider_rate CHECK (((provider_rate >= (0)::numeric) AND (provider_rate <= (1)::numeric))),
    CONSTRAINT ck_scv_rate_sum_cap CHECK (((agent_rate + provider_rate) <= 0.8))
);


--
-- Name: settlement_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settlement_records (
    id uuid NOT NULL,
    order_id character varying(64) NOT NULL,
    activation_id character varying(96) NOT NULL,
    user_id uuid NOT NULL,
    source_key character varying(64) NOT NULL,
    config_version integer NOT NULL,
    agent_user_id uuid,
    provider_user_id uuid,
    paid_usdt numeric(20,6) NOT NULL,
    cashback_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    settlement_base_usdt numeric(20,6) NOT NULL,
    agent_rate numeric(5,4) NOT NULL,
    agent_amount_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    provider_rate numeric(5,4) NOT NULL,
    provider_amount_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    platform_amount_usdt numeric(20,6) NOT NULL,
    status character varying(16) DEFAULT 'settled'::character varying NOT NULL,
    snapshot_json text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_settlement_agent_nonneg CHECK ((agent_amount_usdt >= (0)::numeric)),
    CONSTRAINT ck_settlement_base_nonneg CHECK ((settlement_base_usdt >= (0)::numeric)),
    CONSTRAINT ck_settlement_cashback_nonneg CHECK ((cashback_usdt >= (0)::numeric)),
    CONSTRAINT ck_settlement_paid_nonneg CHECK ((paid_usdt >= (0)::numeric)),
    CONSTRAINT ck_settlement_platform_nonneg CHECK ((platform_amount_usdt >= (0)::numeric)),
    CONSTRAINT ck_settlement_provider_nonneg CHECK ((provider_amount_usdt >= (0)::numeric))
);


--
-- Name: signal_account_meta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.signal_account_meta (
    source_key character varying(64) NOT NULL,
    account_login character varying(64),
    server character varying(128),
    currency character varying(16),
    balance numeric(20,4) DEFAULT 0 NOT NULL,
    as_of character varying(32),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: signal_deals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.signal_deals (
    id integer NOT NULL,
    deal_ticket character varying(64) NOT NULL,
    source_key character varying(64) NOT NULL,
    account_login character varying(64),
    server character varying(128),
    currency character varying(16),
    time_iso character varying(32),
    time_msc bigint DEFAULT 0 NOT NULL,
    symbol character varying(32),
    side character varying(16),
    entry character varying(16),
    volume numeric(20,4) DEFAULT 0 NOT NULL,
    price numeric(24,8) DEFAULT 0 NOT NULL,
    profit numeric(20,4) DEFAULT 0 NOT NULL,
    swap numeric(20,4) DEFAULT 0 NOT NULL,
    commission numeric(20,4) DEFAULT 0 NOT NULL,
    position_id character varying(64),
    imported_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: signal_deals_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.signal_deals_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: signal_deals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.signal_deals_id_seq OWNED BY public.signal_deals.id;


--
-- Name: signal_entitlements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.signal_entitlements (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    source_key character varying(64) NOT NULL,
    max_followers integer DEFAULT 1 NOT NULL,
    status character varying(16) DEFAULT 'active'::character varying NOT NULL,
    grant_source character varying(16) DEFAULT 'manual'::character varying NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    source_order_id uuid,
    note character varying(200),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscriptions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    plan_id bigint NOT NULL,
    source_order_id uuid,
    status character varying(16) NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT subscriptions_check CHECK ((expires_at > starts_at))
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    email character varying(254) NOT NULL,
    password_hash character varying(128) NOT NULL,
    status character varying(16) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    token_version integer DEFAULT 0 NOT NULL,
    nickname character varying(50),
    inviter_id uuid,
    invite_code character varying(32)
);


--
-- Name: wallet_ledger; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wallet_ledger (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    order_id character varying(64),
    direction character varying(8) NOT NULL,
    amount_usdt numeric(20,6) NOT NULL,
    business_type character varying(24) NOT NULL,
    source_ref character varying(128),
    idempotency_key character varying(128) NOT NULL,
    reverse_of uuid,
    balance_after_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    note character varying(200),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_wallet_ledger_amount_pos CHECK ((amount_usdt > (0)::numeric)),
    CONSTRAINT ck_wallet_ledger_business_type CHECK (((business_type)::text = ANY (ARRAY[('rebate'::character varying)::text, ('provider_share'::character varying)::text, ('cashback'::character varying)::text, ('debt_repay'::character varying)::text, ('withdraw_freeze'::character varying)::text, ('withdraw_burn'::character varying)::text, ('withdraw_release'::character varying)::text, ('reversal'::character varying)::text, ('manual_adjust'::character varying)::text]))),
    CONSTRAINT ck_wallet_ledger_direction CHECK (((direction)::text = ANY (ARRAY[('credit'::character varying)::text, ('debit'::character varying)::text])))
);


--
-- Name: wallets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wallets (
    user_id uuid NOT NULL,
    available_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    frozen_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    debt_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    lifetime_earned_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    lifetime_withdrawn_usdt numeric(20,6) DEFAULT 0 NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_wallets_available_nonneg CHECK ((available_usdt >= (0)::numeric)),
    CONSTRAINT ck_wallets_debt_nonneg CHECK ((debt_usdt >= (0)::numeric)),
    CONSTRAINT ck_wallets_frozen_nonneg CHECK ((frozen_usdt >= (0)::numeric)),
    CONSTRAINT ck_wallets_version_nonneg CHECK ((version >= 0))
);


--
-- Name: payment_operation_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_operation_events ALTER COLUMN id SET DEFAULT nextval('public.payment_operation_events_id_seq'::regclass);


--
-- Name: payment_scan_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_events ALTER COLUMN id SET DEFAULT nextval('public.payment_scan_events_id_seq'::regclass);


--
-- Name: payment_status_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_status_events ALTER COLUMN id SET DEFAULT nextval('public.payment_status_events_id_seq'::regclass);


--
-- Name: payment_transfers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transfers ALTER COLUMN id SET DEFAULT nextval('public.payment_transfers_id_seq'::regclass);


--
-- Name: plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans ALTER COLUMN id SET DEFAULT nextval('public.plans_id_seq'::regclass);


--
-- Name: signal_deals id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.signal_deals ALTER COLUMN id SET DEFAULT nextval('public.signal_deals_id_seq'::regclass);


--
-- Name: account_position_snapshots account_position_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_position_snapshots
    ADD CONSTRAINT account_position_snapshots_pkey PRIMARY KEY (id);


--
-- Name: activation_events activation_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activation_events
    ADD CONSTRAINT activation_events_pkey PRIMARY KEY (id);


--
-- Name: activation_nonces activation_nonces_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activation_nonces
    ADD CONSTRAINT activation_nonces_pkey PRIMARY KEY (id);


--
-- Name: admin_actions admin_actions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_actions
    ADD CONSTRAINT admin_actions_pkey PRIMARY KEY (id);


--
-- Name: admin_users admin_users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_users
    ADD CONSTRAINT admin_users_pkey PRIMARY KEY (id);


--
-- Name: admin_users admin_users_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_users
    ADD CONSTRAINT admin_users_username_key UNIQUE (username);


--
-- Name: agent_commissions agent_commissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_commissions
    ADD CONSTRAINT agent_commissions_pkey PRIMARY KEY (id);


--
-- Name: agent_profiles agent_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_profiles
    ADD CONSTRAINT agent_profiles_pkey PRIMARY KEY (id);


--
-- Name: agent_profiles agent_profiles_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_profiles
    ADD CONSTRAINT agent_profiles_user_id_key UNIQUE (user_id);


--
-- Name: broker_account_identities broker_account_identities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.broker_account_identities
    ADD CONSTRAINT broker_account_identities_pkey PRIMARY KEY (id);


--
-- Name: f3_credential_issues f3_credential_issues_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.f3_credential_issues
    ADD CONSTRAINT f3_credential_issues_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: payment_address_cursors payment_address_cursors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_address_cursors
    ADD CONSTRAINT payment_address_cursors_pkey PRIMARY KEY (wallet_key, derivation_path);


--
-- Name: payment_gas_jobs payment_gas_jobs_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_gas_jobs
    ADD CONSTRAINT payment_gas_jobs_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: payment_gas_jobs payment_gas_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_gas_jobs
    ADD CONSTRAINT payment_gas_jobs_pkey PRIMARY KEY (id);


--
-- Name: payment_intents payment_intents_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_intents
    ADD CONSTRAINT payment_intents_order_id_key UNIQUE (order_id);


--
-- Name: payment_intents payment_intents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_intents
    ADD CONSTRAINT payment_intents_pkey PRIMARY KEY (id);


--
-- Name: payment_intents payment_intents_receive_address_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_intents
    ADD CONSTRAINT payment_intents_receive_address_key UNIQUE (receive_address);


--
-- Name: payment_intents payment_intents_wallet_key_derivation_path_derivation_index_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_intents
    ADD CONSTRAINT payment_intents_wallet_key_derivation_path_derivation_index_key UNIQUE (wallet_key, derivation_path, derivation_index);


--
-- Name: payment_operation_events payment_operation_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_operation_events
    ADD CONSTRAINT payment_operation_events_pkey PRIMARY KEY (id);


--
-- Name: payment_scan_checkpoints payment_scan_checkpoints_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_checkpoints
    ADD CONSTRAINT payment_scan_checkpoints_pkey PRIMARY KEY (chain_id, token_contract, block_number);


--
-- Name: payment_scan_cursors payment_scan_cursors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_cursors
    ADD CONSTRAINT payment_scan_cursors_pkey PRIMARY KEY (chain_id, token_contract);


--
-- Name: payment_scan_events payment_scan_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_events
    ADD CONSTRAINT payment_scan_events_pkey PRIMARY KEY (id);


--
-- Name: payment_scan_resolutions payment_scan_resolutions_admin_action_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_resolutions
    ADD CONSTRAINT payment_scan_resolutions_admin_action_id_key UNIQUE (admin_action_id);


--
-- Name: payment_scan_resolutions payment_scan_resolutions_pause_event_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_resolutions
    ADD CONSTRAINT payment_scan_resolutions_pause_event_id_key UNIQUE (pause_event_id);


--
-- Name: payment_scan_resolutions payment_scan_resolutions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_resolutions
    ADD CONSTRAINT payment_scan_resolutions_pkey PRIMARY KEY (id);


--
-- Name: payment_status_events payment_status_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_status_events
    ADD CONSTRAINT payment_status_events_pkey PRIMARY KEY (id);


--
-- Name: payment_sweep_jobs payment_sweep_jobs_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_sweep_jobs
    ADD CONSTRAINT payment_sweep_jobs_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: payment_sweep_jobs payment_sweep_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_sweep_jobs
    ADD CONSTRAINT payment_sweep_jobs_pkey PRIMARY KEY (id);


--
-- Name: payment_transfers payment_transfers_chain_id_tx_hash_log_index_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transfers
    ADD CONSTRAINT payment_transfers_chain_id_tx_hash_log_index_key UNIQUE (chain_id, tx_hash, log_index);


--
-- Name: payment_transfers payment_transfers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transfers
    ADD CONSTRAINT payment_transfers_pkey PRIMARY KEY (id);


--
-- Name: plans plans_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_code_key UNIQUE (code);


--
-- Name: plans plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_pkey PRIMARY KEY (id);


--
-- Name: promotion_versions promotion_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotion_versions
    ADD CONSTRAINT promotion_versions_pkey PRIMARY KEY (id);


--
-- Name: risk_events risk_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_events
    ADD CONSTRAINT risk_events_pkey PRIMARY KEY (id);


--
-- Name: settlement_config_versions settlement_config_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlement_config_versions
    ADD CONSTRAINT settlement_config_versions_pkey PRIMARY KEY (id);


--
-- Name: settlement_records settlement_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlement_records
    ADD CONSTRAINT settlement_records_pkey PRIMARY KEY (id);


--
-- Name: signal_account_meta signal_account_meta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.signal_account_meta
    ADD CONSTRAINT signal_account_meta_pkey PRIMARY KEY (source_key);


--
-- Name: signal_deals signal_deals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.signal_deals
    ADD CONSTRAINT signal_deals_pkey PRIMARY KEY (id);


--
-- Name: signal_entitlements signal_entitlements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.signal_entitlements
    ADD CONSTRAINT signal_entitlements_pkey PRIMARY KEY (id);


--
-- Name: subscriptions subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_pkey PRIMARY KEY (id);


--
-- Name: activation_events uq_activation_activation_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activation_events
    ADD CONSTRAINT uq_activation_activation_id UNIQUE (activation_id);


--
-- Name: activation_nonces uq_activation_nonce; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activation_nonces
    ADD CONSTRAINT uq_activation_nonce UNIQUE (nonce);


--
-- Name: activation_events uq_activation_order_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activation_events
    ADD CONSTRAINT uq_activation_order_id UNIQUE (order_id);


--
-- Name: broker_account_identities uq_broker_identity; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.broker_account_identities
    ADD CONSTRAINT uq_broker_identity UNIQUE (broker_server, trading_login);


--
-- Name: agent_commissions uq_commission_agent_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_commissions
    ADD CONSTRAINT uq_commission_agent_order UNIQUE (agent_id, order_id);


--
-- Name: signal_entitlements uq_entitlements_user_source; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.signal_entitlements
    ADD CONSTRAINT uq_entitlements_user_source UNIQUE (user_id, source_key);


--
-- Name: orders uq_orders_id_user_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT uq_orders_id_user_id UNIQUE (id, user_id);


--
-- Name: account_position_snapshots uq_pos_snapshot_mapping_seq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_position_snapshots
    ADD CONSTRAINT uq_pos_snapshot_mapping_seq UNIQUE (mapping_id, seq);


--
-- Name: settlement_config_versions uq_scv_version; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlement_config_versions
    ADD CONSTRAINT uq_scv_version UNIQUE (version);


--
-- Name: settlement_records uq_settlement_order_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlement_records
    ADD CONSTRAINT uq_settlement_order_id UNIQUE (order_id);


--
-- Name: signal_deals uq_signal_deals_ticket; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.signal_deals
    ADD CONSTRAINT uq_signal_deals_ticket UNIQUE (deal_ticket);


--
-- Name: wallet_ledger uq_wallet_ledger_idem; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_ledger
    ADD CONSTRAINT uq_wallet_ledger_idem UNIQUE (idempotency_key);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: wallet_ledger wallet_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_ledger
    ADD CONSTRAINT wallet_ledger_pkey PRIMARY KEY (id);


--
-- Name: wallets wallets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallets
    ADD CONSTRAINT wallets_pkey PRIMARY KEY (user_id);


--
-- Name: idx_activation_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_activation_user ON public.activation_events USING btree (user_id, created_at);


--
-- Name: idx_admin_actions_admin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_admin_actions_admin ON public.admin_actions USING btree (admin_id, created_at);


--
-- Name: idx_agent_profiles_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_agent_profiles_status ON public.agent_profiles USING btree (status);


--
-- Name: idx_agent_profiles_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_agent_profiles_user ON public.agent_profiles USING btree (user_id);


--
-- Name: idx_broker_identity_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_broker_identity_user ON public.broker_account_identities USING btree (verified_user_id);


--
-- Name: idx_commission_agent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_commission_agent ON public.agent_commissions USING btree (agent_id);


--
-- Name: idx_commission_invited; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_commission_invited ON public.agent_commissions USING btree (invited_user_id);


--
-- Name: idx_entitlements_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entitlements_source ON public.signal_entitlements USING btree (source_key);


--
-- Name: idx_entitlements_user_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entitlements_user_status ON public.signal_entitlements USING btree (user_id, status);


--
-- Name: idx_f3_cred_issues_admin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_f3_cred_issues_admin ON public.f3_credential_issues USING btree (admin_id, created_at);


--
-- Name: idx_f3_cred_issues_jti; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_f3_cred_issues_jti ON public.f3_credential_issues USING btree (jti);


--
-- Name: idx_nonce_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_nonce_user ON public.activation_nonces USING btree (user_id, expires_at);


--
-- Name: idx_payment_scan_checkpoints_recent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_scan_checkpoints_recent ON public.payment_scan_checkpoints USING btree (chain_id, token_contract, block_number DESC);


--
-- Name: idx_payment_scan_events_recent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_scan_events_recent ON public.payment_scan_events USING btree (chain_id, token_contract, created_at DESC);


--
-- Name: idx_payment_scan_resolutions_admin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_scan_resolutions_admin ON public.payment_scan_resolutions USING btree (admin_user_id, created_at DESC);


--
-- Name: idx_payment_status_events_intent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_status_events_intent ON public.payment_status_events USING btree (payment_intent_id, created_at);


--
-- Name: idx_payment_transfers_block; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_transfers_block ON public.payment_transfers USING btree (chain_id, block_number);


--
-- Name: idx_payment_transfers_intent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_transfers_intent ON public.payment_transfers USING btree (payment_intent_id, transfer_status);


--
-- Name: idx_payment_transfers_intent_block_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_transfers_intent_block_time ON public.payment_transfers USING btree (payment_intent_id, block_timestamp) WHERE (block_timestamp IS NOT NULL);


--
-- Name: idx_pos_snapshot_latest; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pos_snapshot_latest ON public.account_position_snapshots USING btree (mapping_id, seq);


--
-- Name: idx_pos_snapshot_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pos_snapshot_user ON public.account_position_snapshots USING btree (user_id, source_key);


--
-- Name: idx_promo_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_promo_source ON public.promotion_versions USING btree (source_key, version);


--
-- Name: idx_risk_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_risk_order ON public.risk_events USING btree (order_id);


--
-- Name: idx_risk_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_risk_user ON public.risk_events USING btree (user_id, created_at);


--
-- Name: idx_settlement_agent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_settlement_agent ON public.settlement_records USING btree (agent_user_id);


--
-- Name: idx_settlement_provider; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_settlement_provider ON public.settlement_records USING btree (provider_user_id);


--
-- Name: idx_signal_deals_source_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_signal_deals_source_time ON public.signal_deals USING btree (source_key, time_msc);


--
-- Name: idx_wallet_ledger_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wallet_ledger_order ON public.wallet_ledger USING btree (order_id);


--
-- Name: idx_wallet_ledger_reverse; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wallet_ledger_reverse ON public.wallet_ledger USING btree (reverse_of);


--
-- Name: idx_wallet_ledger_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wallet_ledger_user ON public.wallet_ledger USING btree (user_id, created_at);


--
-- Name: uq_users_invite_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_users_invite_code ON public.users USING btree (invite_code) WHERE (invite_code IS NOT NULL);


--
-- Name: f3_credential_issues trg_f3_cred_no_delete; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_f3_cred_no_delete BEFORE DELETE ON public.f3_credential_issues FOR EACH ROW EXECUTE FUNCTION public.f3_credential_issues_append_only();

ALTER TABLE public.f3_credential_issues ENABLE ALWAYS TRIGGER trg_f3_cred_no_delete;


--
-- Name: f3_credential_issues trg_f3_cred_no_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_f3_cred_no_truncate BEFORE TRUNCATE ON public.f3_credential_issues FOR EACH STATEMENT EXECUTE FUNCTION public.f3_credential_issues_append_only();

ALTER TABLE public.f3_credential_issues ENABLE ALWAYS TRIGGER trg_f3_cred_no_truncate;


--
-- Name: f3_credential_issues trg_f3_cred_no_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_f3_cred_no_update BEFORE UPDATE ON public.f3_credential_issues FOR EACH ROW EXECUTE FUNCTION public.f3_credential_issues_append_only();

ALTER TABLE public.f3_credential_issues ENABLE ALWAYS TRIGGER trg_f3_cred_no_update;


--
-- Name: payment_scan_events trg_payment_scan_events_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_payment_scan_events_append_only BEFORE DELETE OR UPDATE ON public.payment_scan_events FOR EACH ROW EXECUTE FUNCTION public.reject_payment_append_only_mutation();


--
-- Name: payment_scan_events trg_payment_scan_events_no_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_payment_scan_events_no_truncate BEFORE TRUNCATE ON public.payment_scan_events FOR EACH STATEMENT EXECUTE FUNCTION public.reject_payment_append_only_mutation();


--
-- Name: payment_status_events trg_payment_status_events_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_payment_status_events_append_only BEFORE DELETE OR UPDATE ON public.payment_status_events FOR EACH ROW EXECUTE FUNCTION public.reject_payment_append_only_mutation();


--
-- Name: payment_status_events trg_payment_status_events_no_truncate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_payment_status_events_no_truncate BEFORE TRUNCATE ON public.payment_status_events FOR EACH STATEMENT EXECUTE FUNCTION public.reject_payment_append_only_mutation();


--
-- Name: activation_events activation_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activation_events
    ADD CONSTRAINT activation_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: admin_actions admin_actions_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_actions
    ADD CONSTRAINT admin_actions_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES public.admin_users(id);


--
-- Name: payment_intents fk_payment_intents_order_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_intents
    ADD CONSTRAINT fk_payment_intents_order_user FOREIGN KEY (order_id, user_id) REFERENCES public.orders(id, user_id);


--
-- Name: orders orders_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES public.plans(id);


--
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: payment_gas_jobs payment_gas_jobs_payment_intent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_gas_jobs
    ADD CONSTRAINT payment_gas_jobs_payment_intent_id_fkey FOREIGN KEY (payment_intent_id) REFERENCES public.payment_intents(id);


--
-- Name: payment_gas_jobs payment_gas_jobs_sweep_job_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_gas_jobs
    ADD CONSTRAINT payment_gas_jobs_sweep_job_id_fkey FOREIGN KEY (sweep_job_id) REFERENCES public.payment_sweep_jobs(id);


--
-- Name: payment_intents payment_intents_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_intents
    ADD CONSTRAINT payment_intents_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: payment_scan_resolutions payment_scan_resolutions_admin_action_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_resolutions
    ADD CONSTRAINT payment_scan_resolutions_admin_action_id_fkey FOREIGN KEY (admin_action_id) REFERENCES public.admin_actions(id);


--
-- Name: payment_scan_resolutions payment_scan_resolutions_admin_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_resolutions
    ADD CONSTRAINT payment_scan_resolutions_admin_user_id_fkey FOREIGN KEY (admin_user_id) REFERENCES public.admin_users(id);


--
-- Name: payment_scan_resolutions payment_scan_resolutions_pause_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_scan_resolutions
    ADD CONSTRAINT payment_scan_resolutions_pause_event_id_fkey FOREIGN KEY (pause_event_id) REFERENCES public.payment_scan_events(id);


--
-- Name: payment_status_events payment_status_events_payment_intent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_status_events
    ADD CONSTRAINT payment_status_events_payment_intent_id_fkey FOREIGN KEY (payment_intent_id) REFERENCES public.payment_intents(id);


--
-- Name: payment_sweep_jobs payment_sweep_jobs_payment_intent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_sweep_jobs
    ADD CONSTRAINT payment_sweep_jobs_payment_intent_id_fkey FOREIGN KEY (payment_intent_id) REFERENCES public.payment_intents(id);


--
-- Name: payment_transfers payment_transfers_payment_intent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transfers
    ADD CONSTRAINT payment_transfers_payment_intent_id_fkey FOREIGN KEY (payment_intent_id) REFERENCES public.payment_intents(id);


--
-- Name: settlement_records settlement_records_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlement_records
    ADD CONSTRAINT settlement_records_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: signal_entitlements signal_entitlements_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.signal_entitlements
    ADD CONSTRAINT signal_entitlements_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: subscriptions subscriptions_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES public.plans(id);


--
-- Name: subscriptions subscriptions_source_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_source_order_id_fkey FOREIGN KEY (source_order_id) REFERENCES public.orders(id);


--
-- Name: subscriptions subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: wallet_ledger wallet_ledger_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_ledger
    ADD CONSTRAINT wallet_ledger_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: wallets wallets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallets
    ADD CONSTRAINT wallets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- PostgreSQL database dump complete
--

\unrestrict c6zO1GEuPOl65ezsl1j0gtTCDETpyEtY6SheTRTerWnu6lvcxxgudLSfwH9RLvF


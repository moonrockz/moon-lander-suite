---
type: Engineering Requirements Document
title: Portable application behavior
description: Observable requirements across language bindings.
owner: Moonrockz
---

# Portable application behavior

Use these rules to implement the [product intent](intent.md). A case name
identifies the example for a human, and the stable tag identifies it across runs.

| Rule | Required observation | Verification in the kit |
| --- | --- | --- |
| ML-1a | Explicit settings override defaults. Binding preserves the winning source and reports invalid paths. | configuration.feature, binding.feature |
| ML-1b | Profile selection respects explicit roots. Time limits preserve units and reject invalid sequences. | profiles.feature, time_limits.feature |
| ML-1c | Diagnostics retain codes. Structured logs resolve properties and template holes consistently. | observability.feature |
| ML-1d | Merge caller-ordered inputs and expose unknown keys with their winning sources. | layers.feature |
| ML-1e | Filter by category, preserve structured records and account for log delivery, shutdown and retention. | log_delivery.feature |
| ML-1f | Bind structured settings across ordered sources and report invalid fields together. | options.feature |
| ML-1g | Preserve ordinary keys and resolve marked secrets explicitly. | options.feature |
| ML-1h | Select named options and publish only validated replacements. | options.feature |
| ML-2a | A sender has one typed handler. A rejection bypasses it. Context and transformed replies reach the caller. | messaging.feature, reply and reject |
| ML-2b | Ordered and concurrent publication attempt every subscriber and report all failures in registration order. | messaging.feature, publish and concurrent |
| ML-3a | A counter observes earlier additions. Lifecycle identity, gather order, capped delays and round robin are observable. | messaging.feature, counter through workers |
| ML-3b | Retries saturate at their cap. A shipment retains its cause and correlation and the reactor saves progress before stop. | messaging.feature, retry and shipment |
| ML-3c | Bound mailbox admission, ask deadlines, worker restarts and retries. Join cancelled gathers. | resilience.feature |
| ML-3d | Recover ordered projections independently, bound retries and account for every skipped event. | recovery.feature |
| ML-4a | [Prepare a host](hosting.md) once per run with isolated state and unique service registrations. | hosting.feature, registration, prepare and reuse |
| ML-4b | Start and stop in ordered passes around one command. Respect readiness, eligibility and stop requests. | hosting.feature, lifecycle, partial, request and late |
| ML-4c | Retain the first cause and every failure through shutdown. | hosting.feature, failures |
| ML-4d | [Own dependencies](hosting.md#ml-4d--own-dependencies) for a run, operation or worker and report acquisition, work and release failures. | services.feature |
| ML-4e | [Supervise work](hosting.md#ml-4e--supervise-work) and apply one shutdown budget to the whole run after a stop. | supervision.feature |
| ML-4f | [Handle process signals](hosting.md#ml-4f--handle-process-signals), retain failures and apply the configured shutdown budget. | process.feature |

Each binding must pass the same scenario expectations. Compare exact case IDs,
scenario names and successful outcomes. Exclude elapsed time, language-specific
error representations and VM details unless an example explicitly requires them.

## ML-1d — Configuration layers

An application may supply configuration layers in order, including decoded
documents, captured variables and command-line settings. Each document has
a table at its root. Report a malformed root with its source, without its
value. File discovery and format-specific parsing belong to the caller
when it supplies a decoded document.

Later settings win. Ordinary tables merge by key. Lists and atomic tables
replace the entire earlier value. The caller identifies atomic tables on
input, before merging. A later ordinary table can replace an atomic table
without inheriting any of its fields. Only the whole atomic value has an
origin. An application can exclude complete environment variable names or
prefixes before interpretation. Compare them without ASCII case distinctions.
Excluding one name leaves its descendants eligible.

A caller can enumerate the immediate literal keys of a merged table, descend
into nested tables and read each winning leaf with its source. A dot in a
key stays part of the key. An explicit empty table is distinguishable from
a missing setting. The examples compare sets of keys independently of order.

## ML-1e — Log delivery

Select the longest matching category override before rendering. Match the
category itself or a descendant separated by a dot. Fall back to the configured
minimum. Text and JSON Lines each produce one physical line per event.
JSON preserves the rendered message, template and ordered context and bound
properties, including duplicate names and typed values.

A bounded session has one writer. Its capacity counts waiting events.
When full, either wait for space or report refusal to the caller immediately.
Never silently replace a queued event. Attempt accepted events in order.
A failed write leaves later events eligible. Bound failure reporting by
retaining counts and the first write failure. Report flush failure separately.

Keep admission open through host shutdown hooks. On return, close admission,
drain accepted events and flush once before returning the host outcome and
delivery report. Preserve both application and logging failures.

For size-based log rotation, count encoded bytes including the line ending.
Roll a nonempty file before a record would exceed its limit. Exact fits stay
in place. An oversized record occupies a file by itself. Retain the configured
number of newest archives in addition to the active file.

## ML-2 — Mediator exits

A handler has a typed signature fixed at composition time. The common route
must work without reflection, dynamic proxies or classpath scanning.
Compile-time generation and directly composed values can both meet this rule.

| Shared case suffix | Contract |
| --- | --- |
| nested | The first attached layer enters first and exits last. Context reaches both layers and the handler unchanged. |
| immediate | One topic middleware receives one complete aggregate after every delivery. Its display text excludes event and cause values. Middleware may recover. |
| local-limit | Expiration inside a subscriber keeps its limit and position. The next subscriber still receives the event. |
| call-limit | The enclosing deadline stops work and returns the original limit. |
| cancel-send | Interrupt a waiting handler. Its cleanup and the enclosing cleanup each run once. |
| cancel-publish | A prior failure cannot hide cancellation. Stop the active subscriber and leave later subscribers unstarted. |

The last three traces exclude success-only hooks. A binding must observe entry
before cancelling. A timeout ends a deliberately blocked operation. Measure the
reported budget, never scheduler speed. These examples do not specify a particular
runtime driver, host suspension mechanism or scheduling implementation.

## ML-3c — Actor resilience

A bounded mailbox has a positive capacity for queued messages. The message
being handled occupies no queue slot. Backpressure makes a normal send wait
for space. An immediate send reports full distinctly from closed. Cancelling
a waiting sender releases it without adding its pending message.

One ask deadline covers admission and the reply. An unaccepted message
expires without delivery. After acceptance, timeout abandons only this reply.
The actor can finish the work and later asks receive their own replies.
Caller cancellation takes precedence over timeout.

A worker restart responds to an explicit recovery request. Spend one delay
from that worker's finite schedule, restore its initial state, report the
restart at the same address and resume pending messages in order. Never
replay the triggering message. Its caller can distinguish recovery from
exhaustion. Without a remaining delay, close that mailbox and report the
limit as the terminal reason. Normal stops never restart.

Retry a caller-selected operation separately. Attempt one runs immediately.
Only a retryable error with a remaining delay permits another attempt.
Return the first success or the final error. Cancellation interrupts backoff
and prevents further attempts.

A cancellable gather preserves input order on success. Once cancellation
is observed, skip unstarted branches and join active branches through
cleanup before reporting cancellation. Discard partial results.

## ML-1f — Formats and typed binding

An explicit provider decodes a document to a table and identifies its source.
Apply the same ordered merge to all formats, including caller-supplied layers.
Bind nested records, optional values, lists and string-keyed maps. Preserve
literal map keys. Allow unknown keys by default. Strict binding reports
unexpected fields alongside independent decode failures with their sources.
Validate the complete candidate before admitting a command.

## ML-1g — Secret references

Use the dollar-prefixed syntax proposed in [Morphir #1231](https://github.com/finos/morphir/issues/1231).
The proposal is still open upstream. This rule defines the suite contract.

| Single key | Payload |
| --- | --- |
| `$env` | Nonempty environment variable name |
| `$file` | Nonempty file path |
| `$command` | Nonempty argument list with a nonempty executable name |
| `$keyring` | Exactly two nonempty strings named `service` and `account` |

In TOML write `password = { "$env" = "DATABASE_PASSWORD" }`. In JSON
write `{"password":{"$env":"DATABASE_PASSWORD"}}`. In YAML write
`password: { $env: DATABASE_PASSWORD }`.

Ignore the document root's `$schema` metadata. Reserve every other key
starting with `$` at every depth, including within lists. Reject unknown
markers, malformed payloads, mixed tables and a reference at the document
root before merging, even when a later layer would hide the error. Name
the source and offending key without printing the payload. Bare `file`,
`env`, `command` and `keyring` remain ordinary keys. Applications may still
supply an explicit atomic predicate under ML-1d.

A reference merges as one leaf with a single source. Bind it as an unresolved
reference. Only an explicit call to an application provider may resolve it.
Keep resolved text out of snapshots, default display, reports and errors.

## ML-1h — Options and reload

A named lookup selects a specific validated section and rejects absent names.
Capture one options snapshot for an operation. A reload must parse, bind
and validate a candidate before replacing the current revision. Failure
leaves the current revision intact and sends no change notification.
Publish successful replacements atomically and notify after publication.
Readers already holding a snapshot continue to observe its original values.

## ML-3d — Durable event processing

Append a record with a stable ID to a named stream. Assign positive, increasing
positions and return records in order after the requested position. Repeating
an identical append returns its original position. Reject reuse of an ID in
the same stream with a different payload or correlation. A different stream
may reuse the ID.

Each stream and consumer pair owns a checkpoint and projection state. Start
at position zero with the supplied initial state. Commit the next position
and resulting state together or leave both unchanged. A stale writer cannot
replace newer progress. Reopen at the last committed pair. Treat unreadable
or malformed stored data as a failure, never as a new store.

Delivery is at least once. A restart can repeat a handler whose result was
not committed. Use the stream and event ID to deduplicate external effects
that cannot participate in the commit. Preserve event identity and correlation
across retries. Report the attempted position, attempt number, retry delays
and remaining lag without including the payload.

Retry only transient failures. Limit retries per delivery, cap delays and
honor cancellation during waits. On permanent failure or exhaustion, stop
without advancing by default. If explicitly configured to continue, save a
dead letter identifying the original event, consumer, reason and attempt
count together with the checkpoint. Retain the previous projection state.
A failed commit cannot silently skip a record. A supervised consumer waits
at the tail, handles new records and joins on shutdown. After observing
cancellation it admits no further deliveries.

---
type: Product Requirements Document
title: Predict what a caller receives
description: Portable outcomes for application developers.
owner: Moonrockz
---

# Predict what a caller receives

When migrating an order service, a developer needs to know which settings
won, whether a command ran once and whether delivery reached each subscriber.

- ML-1. Resolve the same configuration inputs to the same values, sources
  and diagnostic codes. Let applications choose their input order and inspect
  settings whose keys are known only at runtime. Render only the properties selected for logging.
  Bind nested settings, resolve secrets explicitly and keep the last valid
  options available across reloads. Filter by category and account for accepted events through host shutdown.
- ML-2. Route typed requests without runtime lookup. Let the caller distinguish
  rejection from handler failure and know which subscribers failed.
- ML-3. Preserve message order for one actor. Bound queued work, waiting and recovery,
  and let callers cancel parallel work. Follow an accepted order through
  a correlated shipment to its saved checkpoint. Recover each consumer's
  committed state after interruption, inspect failed events and stop processing
  without admitting new work after cancellation.
- ML-4. [Host an application](hosting.md) so the command sees ready services,
  partial startup releases only acquired resources and the caller can tell
  why the run ended even if cleanup also failed. Bind dependencies to the run, operation or
  worker that owns them and release them when its work ends. Stop supervised
  work together and report when shutdown exceeds its budget. On interrupt or
  termination, let operators see the signal, the original cause and any
  failures without losing the process exit status.

The [portable rules](contracts.md) and executable examples narrow each claim.
Passing one example does not qualify an entire platform.

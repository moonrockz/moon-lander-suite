---
type: Engineering Requirements Document
title: Portable application behavior
description: Observable requirements shared by both bindings.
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
| ML-2a | A sender has one typed handler. A rejection bypasses it. Context and transformed replies reach the caller. | messaging.feature, reply and reject |
| ML-2b | Ordered and concurrent publication attempt every subscriber and report all failures in registration order. | messaging.feature, publish and concurrent |
| ML-3a | A counter observes earlier additions. Lifecycle identity, gather order, capped delays and round robin are observable. | messaging.feature, counter through workers |
| ML-3b | Retries saturate at their cap. A shipment retains its cause and correlation and the reactor saves progress before stop. | messaging.feature, retry and shipment |

Each binding must pass the same scenario expectations. Compare exact case IDs,
scenario names and successful outcomes. Exclude elapsed time, language-specific
error representations and VM details unless an example explicitly requires them.

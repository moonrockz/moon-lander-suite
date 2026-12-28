---
type: Product Intent
id: qualify-mediator-parity
product_urn: "urn:mc:product:moon-lander-suite"
title: "Compare mediator exits from one suite (J2.6)"
description: Distinguish a subscriber timeout from a cancelled publication.
status: stable
owner: Moonrockz
---

# Compare mediator exits from one suite (J2.6)

## Purpose

A maintainer needs to distinguish a subscriber timeout from caller cancellation and see which cleanup ran. Four existing shared dispatch cases leave that decision to separate test suites. Editing fixtures in either implementation also makes ownership unclear.

## Scope

Use moonrockz/moon-lander-suite as the parent for shared intent, vocabulary, portable specifications and case bytes. Keep implementation-specific specs, adapters and reports in their repositories. Exercise six additional paths, retain the 44 existing examples and trace the 32 pinned requirements.

```mermaid
journey
    title Change a delivery rule safely
    section Define
      j26.pin Review the suite revision: 5: Maintainer
    section Dispatch
      j26.wrap Observe middleware and fan-out: 5: Developer
      j26.exit Distinguish timeout and cancellation: 4: Developer
    section Verify
      j26.compare Compare both bindings: 5: Maintainer
```

## Evidence to request

Run the shared examples from the same suite revision in both bindings. Check
that the blocked second subscriber stops, the third never runs and cancellation
wins over the first failure. Record the original time budget on a timeout.

Mission Control imported this product intent from the Scala OpenSpec change
`qualify-mediator-parity`. This is a portable snapshot. The archived change
and each implementation's test results remain separate review artifacts.

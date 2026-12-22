---
type: Product Suite
title: Moon-Lander Suite
description: Common contracts for the MoonBit and Scala frameworks.
owner: Moonrockz
products: [/products/moonbit.md, /products/scala.md]
---

# Moon-Lander Suite

Common contracts for the MoonBit and Scala frameworks.

## Charter

An application developer should be able to move a delivery rule between
[MoonBit](products/moonbit.md) and [Scala](products/scala.md) and predict what
a caller observes. The two projects release independently. Shared terms,
portable requirements and examples change here first. A binding supplies
evidence for a specific runtime and declares any remaining differences.

When two bindings disagree, reproduce the same case ID on the same kit.
Resolve ambiguity here before changing either expectation. Keep platform
rules such as event-loop drivers in the implementation that supplies them.

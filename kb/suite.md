---
type: Product Suite
title: Moon-Lander Suite
description: Shared requirements for Moon-Lander applications.
owner: Moonrockz
products: [/products/moonbit.md, /products/scala.md, /products/blood.md]
---

# Moon-Lander Suite

Shared requirements for Moon-Lander applications.

## Charter

An application developer should be able to move an application between
[MoonBit](products/moonbit.md), [Scala](products/scala.md) and
[Blood](products/blood.md) and predict what a caller observes. The
[host](hosting.md) is the foundation for a run. The projects release
independently. Shared terms,
portable requirements and examples change here first. A binding supplies
evidence for a specific runtime and declares any remaining differences.

When two bindings disagree, reproduce the same case ID on the same kit.
Resolve ambiguity here before changing either expectation. Keep platform
rules such as event-loop drivers in the implementation that supplies them.

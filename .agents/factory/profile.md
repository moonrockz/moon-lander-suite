# Moon-Lander portable contract profile

## Command roles

Run `mise run check` for the full gate. The individual commands are in the mise task.
Use `python3 conformance/check.py --help` for sibling comparisons.

## Targets and build rules

Python standard library and Git. Keep both binding builds offline with respect to this suite.

## Suites and test invariants

Require an exact inventory and negative fixture tests. Both bindings own independent assertions.

## File kinds and formatting

UTF-8, LF, sorted case IDs, portable Gherkin and Mission Control knowledge Markdown.

## Language review checklist

Check provenance, stable IDs, examples, link integrity and binding-neutral wording.

## Delivery

Apply SOFTWARE_FACTORY.md. A local check cannot replace paired execution.

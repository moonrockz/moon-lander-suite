# Shipping a shared contract

Follow [the Mission Control workflow](.mission-control/workflows/shared-contract.yaml).
Review product intent before changing a shared outcome. Record new terms in the
dictionary. Keep the binding platforms and unresolved differences in the PR.

1. **Intent.** Describe the user and visible outcome in the knowledge bundle.
2. **Contract.** Update the portable rule and examples together. Use one unique
   `@case.*` tag per scenario and update the sorted inventory. Keep case IDs
   stable across edits. Review any removals against the consumer inventories.
   Run `mise run check`, review the diff and commit the suite first.
3. **Compare.** Copy the contents of `conformance/kit/` to the MoonBit
   `tests/scala-reference/` directory and Scala
   `modules/acceptance/src/test/resources/features/tck/`. Remove retired
   features deliberately. Preserve language-specific files. Put the output of
   `python3 conformance/check.py --lock` in MoonBit
   `tests/scala-reference/suite.lock` and Scala `conformance/suite.lock`.
   Line one is the suite commit. Line two is SHA-256 of the concatenation,
   in filename order, of each UTF-8 basename, NUL and the raw SHA-256 of its
   exact bytes. Run the command below from that suite revision.

   ```sh
   python3 conformance/check.py --moonbit ../moon-lander --scala ../moon-lander-scala
   ```

   Run the MoonBit binding's `mise run test:scala-reference` after committing
   its steps. Update the Scala reference and lock from this export, review
   the separate J1 and J2 inventories, commit and run `mise run tck:compare`.
   Run each implementation's Strict gate. Record the targets, commits,
   mismatches and open gaps. A suite pass alone checks structure only.
4. **Decide.** Obtain owner approval before merging. Land suite changes first,
   then the reference binding, then the consumer. Re-pin and re-run dependent
   checks whenever squash or rebase changes a referenced revision.

## Intent and traceability

Use `mission-control intent adopt` with the OpenSpec source workspace to
capture the agreed purpose and scope. Check the generated link with
`mission-control intent status --check`. Keep the portable product intent and
change name when a local worktree link cannot resolve on another machine.
Do not publish personal workspace identifiers or claim live synchronization
from a snapshot.

The kit accepts English Feature and Scenario declarations with ordinary
steps and tables. Express each example as its own tagged scenario. Outlines,
aliases, backgrounds and feature-level case IDs are outside this subset.

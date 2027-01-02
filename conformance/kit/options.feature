@tck
Feature: Bind layered settings and replace validated options safely

  @case.formats.mixed @ml1f
  Scenario: Merge typed YAML and JSON under command overrides
    Given YAML supplies port 80 and two tags and JSON overrides the port with 81
    When the command sets port 82
    Then the port comes from the command and both tags still come from YAML

  @case.binding.nested @ml1f
  Scenario: Bind a nested record and collections
    When a database port, tags and a map with a literal dotted key are supplied
    Then the record contains the typed values and an absent optional region

  @case.binding.collect @ml1f
  Scenario: Collect independent failures before startup
    When two fields fail decoding and a third key is unknown in strict mode
    Then all three paths and their sources are reported before command admission

  @case.secrets.ordinary @ml1g
  Scenario: An ordinary file key merges with its sibling
    When the base sets logging.file and an overlay sets logging.level
    Then both settings remain with their respective sources

  @case.secrets.replace @ml1g
  Scenario: A marked reference replaces an earlier reference as a unit
    When a file reference is replaced by an environment reference
    Then only the winning reference binds and its provider runs only on explicit resolution

  @case.secrets.invalid @ml1g
  Scenario: Reject malformed reserved keys without echoing payloads
    When a provider has a misspelled key, a sibling key or an invalid payload
    Then loading fails with the source and offending path without the payload

  @case.options.named @ml1h
  Scenario: Resolve independent named options
    Given two named database sections with different ports
    Then each name selects its own port and an unknown name fails

  @case.reload.commit @ml1h
  Scenario: Keep the last valid options until a successful reload
    Given an operation holds the original options
    When an invalid update is followed by a valid one
    Then only the valid update publishes and notifies once
    And the original operation still sees its own revision

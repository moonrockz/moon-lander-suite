@tck
Feature: Resolve application-defined configuration layers

  @case.layers.order @ml1d
  Scenario: Later layers override individual settings in caller order
    Given a system document with mode "safe" and targets "one,two"
    And a decoded project document with mode "fast" and targets "three"
    And APP_MODE selects "debug" and the command line selects mode "check"
    When I merge the system, project, environment and command line in that order
    Then mode is "check" from the command line
    And targets contains only "three" from the project
    When I merge the same inputs in the order system, environment, command line, project
    Then mode is "fast" from the project

  @case.layers.keys @ml1d
  Scenario: An extension can enumerate literal keys and trace leaves
    Given a project table "plugins.export" with literal key "file.name" set to "items" and an empty table "extra"
    When a decoded user document adds "format" set to "json" to that table
    Then the immediate keys are "extra", "file.name" and "format"
    And "file.name" is "items" from the project and "format" is "json" from the user
    And "extra" is empty and "missing" is absent

  @case.layers.exclusions @ml1d
  Scenario: Reserved variables leave nested overrides available
    Given a project setting "workspace.name" of "shop"
    And the excluded variable "APP_WORKSPACE" and excluded prefix "APP_LOG_"
    When I supply "app_workspace=other", "APP_LOG_LEVEL=debug" and "APP_WORKSPACE__PORT=80"
    Then the workspace name stays "shop" and "log_level" is absent
    And the workspace port is 80 from "APP_WORKSPACE__PORT"

  @case.layers.atomic @ml1d
  Scenario: An atomic table replaces an entire subtree
    Given tables containing only a text key "env" are atomic
    When a user replaces a project credential containing "user" and "password" with an env reference to "TOKEN"
    Then the credential is one setting from the user with the reference to "TOKEN"
    And the credential has no separately addressable children

  @case.layers.expand @ml1d
  Scenario: A later ordinary table replaces an atomic setting
    Given tables containing only a text key "env" are atomic
    When a user replaces a project credential referencing "TOKEN" with a table containing user "sam"
    Then the credential contains only "user" set to "sam" from the user

  @case.layers.root @ml1d
  Scenario: A decoded document requires a table root
    When the decoded project document is the text "private-value"
    Then resolution fails with the project source and no value in the message

@tck
Feature: Stop a hosted process on an operating system signal

  @case.process.interrupt @ml4f
  Scenario: Interrupt requests a stop and returns 130
    Given a process watching for interrupt and termination
    When an interrupt requests shutdown
    Then the first cause is a stop request and the signal is interrupt
    And the process returns 130 and releases its watcher

  @case.process.terminate @ml4f
  Scenario: Termination during shutdown preserves the earlier failure
    Given the command has failed and shutdown has begun
    When termination is observed and then an interrupt arrives
    Then the cause remains failure and the command failure is retained
    And the first signal is termination and the process returns 143

  @case.process.settings @ml4f
  Scenario: A shutdown budget override is validated before admission
    Given the shutdown budget defaults to two seconds
    When an environment setting overrides it with 250 milliseconds
    Then the effective budget is 250 milliseconds
    And an override of zero is rejected as a configuration error

  @case.process.logging @ml4f
  Scenario: Structured logs retain shutdown details
    Given a process that receives an interrupt and has a failing Stop hook
    When lifecycle and failure records are emitted
    Then the records identify the phase, failure stage and service
    And the summary records the request, interrupt and exit code 130

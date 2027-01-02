@tck
Feature: Supervise work across host shutdown

  @case.supervision.complete @ml4e
  Scenario: Command completion drains workers before Stopping
    Given a ready host with a waiting worker
    When the command completes successfully
    Then the worker observes cancellation and finishes cleanup before Stopping
    And the run reports completion with exit code 0

  @case.supervision.failure @ml4e
  Scenario: A worker failure interrupts the command and its sibling
    Given the command and worker 0 are waiting
    When worker 1 fails
    Then both waiting tasks finish cleanup before Stopping
    And the report identifies worker 1 and a later failing Stop hook in order
    And the run reports failure with exit code 1

  @case.supervision.cancel @ml4e
  Scenario: Caller cancellation stops the whole run
    Given the command and a worker are waiting
    When the caller cancels the run
    Then both finish cleanup before Stopping and Stopped
    And the run reports a stop request without a work failure

  @case.supervision.budget @ml4e
  Scenario: One shutdown budget covers worker cleanup and all hooks
    Given a ready host with a worker and two eligible Stop hooks
    When the command requests a stop and worker cleanup exhausts the budget
    Then both Stop hooks see the exhausted budget
    And the run retains the request and reports one shutdown timeout with exit code 1

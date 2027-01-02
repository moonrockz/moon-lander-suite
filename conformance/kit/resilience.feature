@tck
Feature: Bound actor work and recover from transient failures

  @case.resilience.full @ml3c
  Scenario: A full mailbox refuses an immediate send
    Given a busy counter with one queue slot holding an addition of 3
    When an immediate addition of 7 is refused as full
    And an ask to add 9 reaches its deadline before admission
    Then releasing the counter leaves only the addition of 3 applied

  @case.resilience.deadline @ml3c
  Scenario: An accepted ask can finish after its caller times out
    Given a counter that holds an accepted addition of 4
    When its caller times out and releases the counter
    Then a new ask to add 1 receives 5 independently of the late reply

  @case.resilience.restart @ml3c
  Scenario: A worker keeps its address and queue across a restart
    Given a counter starting at 2 with one restart available
    When it adds 3 then requests recovery with an addition of 7 queued
    Then the next read returns 9 at the original address after one restart
    And a second recovery request ends that worker with a restart limit error

  @case.resilience.retry @ml3c
  Scenario: Only transient failures consume retry delays
    Given two retry delays
    When the first attempt fails transiently and the second permanently
    Then the caller sees the permanent error after attempts 1 and 2

  @case.resilience.gather @ml3c
  Scenario: Cancellation joins active branches and skips pending work
    Given three inputs and a single active branch
    When the caller cancels while the first branch waits
    Then that branch finishes cleanup before cancellation escapes
    And neither later branch starts and no partial results are returned

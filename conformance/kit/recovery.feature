@tck
Feature: Recover a projection from an ordered event stream

  @case.journal.append @ml3d
  Scenario: Append once and read in stream order
    Given payments a and b in one stream
    When an identical a is appended again and a conflicting a is attempted
    Then a retains position one and the conflict fails
    And reading after one returns b and reading after two returns the tail

  @case.journal.independent @ml3d
  Scenario: Separate progress by stream and consumer
    Given two streams each containing event a
    When only the first consumer commits the first stream
    Then the other consumer and the other stream remain at position zero

  @case.journal.retry @ml3d
  Scenario: Bound transient retries and report lag
    Given two events and a retry schedule capped at 3 milliseconds
    When the first event succeeds on attempt three
    Then the same event and correlation reach all attempts after delays of 2 and 3 milliseconds
    And the committed position is one and the remaining lag is one

  @case.journal.cancel @ml3d
  Scenario: Cancellation interrupts a retry wait
    When the wait after a transient failure is cancelled
    Then there is no second attempt, checkpoint change or dead letter

  @case.journal.stop @ml3d
  Scenario: Stop on a permanent rejection by default
    When the first record is permanently rejected
    Then no retry delay is spent and the record remains pending

  @case.journal.dead @ml3d
  Scenario: Save a dead letter and continue after exhaustion
    Given one retry and a policy to set aside failures
    When a fails twice and b succeeds
    Then one dead letter identifies a with two attempts and a reason
    And only b contributes to the state at position two

  @case.journal.conflict @ml3d
  Scenario: Stale delivery cannot replace a committed result
    When another delivery commits first at the same position
    Then the stale commit fails and the winning state is preserved

  @case.persistence.reopen @ml3d
  Scenario: Resume from the committed state after reopening storage
    Given a projection that committed 250 and has another 500 pending
    When the store is closed and reopened
    Then only the second record is delivered and the total becomes 750 at position two

  @case.persistence.corrupt @ml3d
  Scenario: Reject unreadable progress without resetting it
    When an append encounters malformed persisted data
    Then it fails and the original bytes remain unchanged

  @case.background.stop @ml3d
  Scenario: A supervised consumer processes new work and joins on shutdown
    Given a running consumer at the tail
    When a new event arrives and the host stops after its commit
    Then the consumer exits before the stopping hook observes its checkpoint

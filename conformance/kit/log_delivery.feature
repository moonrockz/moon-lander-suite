@tck
Feature: Route structured logs and account for delivery at shutdown

  @case.logging.category @ml1e
  Scenario: Resolve the most specific category at a segment boundary
    Given a warning minimum with debug for app and error for app.db
    When an information event is logged in app.db.read, app.dbx and apple
    Then only app.dbx reaches the log sink

  @case.logging.json @ml1e
  Scenario: One JSON line retains structured values and embedded newlines
    Given a numeric property named Count and a context value with the same name
    When a message containing a line break is rendered as JSON Lines
    Then one physical record preserves the message and both typed values separately

  @case.delivery.full @ml1e
  Scenario: Reject overflow without displacing accepted events
    Given a stalled writer and a single waiting slot
    When the first event is being written and the second is queued
    Then the third submission reports full immediately
    And releasing the writer delivers only the first and second events in order

  @case.delivery.drain @ml1e
  Scenario: Drain through the last shutdown event before returning
    Given a host using a single waiting slot with backpressure
    When the command and shutdown both log and the command fails
    Then the writer receives the command and shutdown events in order and flushes once
    And the caller still sees the command failure

  @case.delivery.failure @ml1e
  Scenario: Report a failed write and flush independently
    Given the first write and final flush fail
    When two events are accepted and the session ends
    Then the second write succeeds and both failures are visible

  @case.rotation.size @ml1e
  Scenario: Roll whole records and retain the newest archive
    Given a six byte limit with one retained archive
    When two three byte records and two four byte records are appended
    Then the archive contains the first four byte record and the active file contains the last

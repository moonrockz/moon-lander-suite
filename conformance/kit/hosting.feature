@tck
Feature: Host an application

  @case.host.registration @ml4a
  Scenario: A duplicate leaves the service plan intact
    Given a hosted service named "Store" with a Start hook
    When I register another service named "store"
    Then registration fails with the names "Store" and "store" before any hook runs
    And running the plan calls only "Store.Start" before readiness

  @case.host.prepare @ml4a
  Scenario: Invalid configuration prevents startup
    When configuration fails before constructing the application services
    Then no service is constructed and no hook, lifetime event or command runs
    And the exit code is 2

  @case.host.lifecycle @ml4b
  Scenario: One run shares services across six ordered passes
    Given services A and B registered in order with all hooks
    When the command increments the shared count from 0 to 1
    Then the services factory runs once and both Stop hooks observe 1
    And the trace is "A.Starting,B.Starting,A.Start,B.Start,A.Started,B.Started,Started,command,Stopping,B.Stopping,A.Stopping,B.Stop,A.Stop,B.Stopped,A.Stopped,Stopped"
    And the stop reason is "Completed" with exit code 0

  @case.host.partial @ml4b
  Scenario: A failed start cleans up only eligible services
    Given A and C have Start and Stop hooks and B has only Stop, registered in order A, B, C
    When A fails in Start
    Then the trace is "A.Start,Stopping,B.Stop,Stopped"
    And the only failure is "A.Start" and the stop reason is "StartFailed" with exit code 1

  @case.host.request @ml4b
  Scenario: A successful start can request shutdown
    Given services A and B registered in order with Start and Stop hooks
    When A requests stop with code 7 then code 9 during Start and returns successfully
    Then the trace is "A.Start,Stopping,A.Stop,Stopped"
    And the stop reason is "Requested" with exit code 7

  @case.host.late @ml4b
  Scenario: A late readiness observer runs immediately once
    Given a host without hosted services
    When the command registers a Started observer between entry and return
    Then the trace is "Started,entry,late,return,Stopping,Stopped"

  @case.host.failures @ml4c
  Scenario: Cleanup records every failure without replacing the first cause
    Given services A and B registered in order with only Stop hooks
    When the command fails and both Stop hooks request stop and fail
    Then the trace is "Started,command,Stopping,B.Stop,A.Stop,Stopped"
    And the failures in order are "command,B.Stop,A.Stop"
    And both hooks and the outcome report "Failed" with final exit code 1

  @case.host.reuse @ml4a
  Scenario: A second run has a fresh lifetime
    Given a service with Start and Stop hooks on a reusable host
    When Start fails on the first run and succeeds on the second
    Then the first run exits with 1 without running the command or Stop
    And the second run invokes the command and Stop once each with no failures and exit code 0

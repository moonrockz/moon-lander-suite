@tck
Feature: Own dependencies for a bounded lifetime

  @case.services.scopes @ml4d
  Scenario: Two operations share one application and the next run starts fresh
    Given application and operation counters start at zero
    When two operations increment both counters in each of two runs
    Then each run observes application counts 1 and 2 and operation counts 1 and 1

  @case.services.partial @ml4d
  Scenario: A failed inner acquisition releases only the outer dependency
    Given an application dependency has been acquired
    When operation acquisition fails
    Then the operation body and its release are skipped
    And the application dependency is released once after the acquisition failure

  @case.services.cleanup @ml4d
  Scenario: Preserve work and release failures while unwinding dependencies
    Given the application and then the operation acquire dependencies
    When the operation fails and its release also fails
    Then the operation releases once before the application releases once
    And the caller can identify both failures

  @case.services.substitute @ml4d
  Scenario: Substitute a provider without changing the consumer
    Given a consumer reads a name from its provider
    When the same consumer runs with the normal and substitute providers
    Then it reads "live" and "test" respectively

  @case.services.workers @ml4d
  Scenario: Workers own private counters and share an application counter
    Given two workers each own a fresh counter
    When each worker increments its own counter and the application counter twice
    Then both workers observe private counts 1 and 2
    And the application observes 4 before it releases after both workers

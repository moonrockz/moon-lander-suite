---
type: Engineering Requirements Document
title: Host an application
description: The lifecycle shared by command and service applications.
owner: Moonrockz
---

# Host an application

The host owns one run of an application. A command does the work. A hosted
service participates in startup or shutdown, for example to open a store or
flush a log. Applications can use a host without a mediator, actor or server.
A short command and a long-running worker share the same lifecycle.

Consider a command that writes orders to a store and records an audit summary.
Register the store before the audit service. If both start, the audit service
can flush while the store is still open. If audit startup fails, the command
must never write an order, and the store must still close. The caller needs
to know both why the run ended and whether closing the store succeeded.

## ML-4a — Compose and prepare

1. Compose a reusable plan with a command and zero or more named hosted
   services. Building the plan runs no application code. Reject duplicate
   service names without changing the plan. Compare names without regard
   to case and retain the registered spelling for reports.
2. For a CLI, parse arguments before reading configuration. Help returns 0
   and invalid usage returns 2. Neither path constructs services, raises
   lifetime events or invokes the command.
3. Resolve one configuration snapshot for the run. Construct the application's
   typed services once from the final settings. A configuration error returns
   2 and a factory failure returns 1. Neither enters the lifecycle.
4. Give hooks, lifetime observers and the command the same services and host
   lifetime. Changes made by the command must be visible during shutdown.
   Each invocation starts with fresh stop state, subscriptions, eligibility
   and failures, even when reusing a plan after a failed run.

A binding can supply the prepared services directly or combine preparation
steps in a single factory. The contract concerns their order and effects.
The application chooses how to construct its dependencies.

## ML-4b — Run the lifecycle

Each row completes before the next begins. A pass visits every eligible
service with that hook. All six hooks are optional.

| Stage | Order and effect |
| --- | --- |
| Starting, Start, Started | Run each pass in registration order. |
| Started event | Announce readiness once after successful startup. |
| Command | Invoke once if no stop has been requested. |
| Stopping event | Make the first stop reason available before cleanup. |
| Stopping, Stop, Stopped | Run each pass in reverse registration order for services eligible for cleanup. |
| Stopped event | Announce the end once after the last cleanup attempt. |

A service becomes eligible when its Start hook returns successfully. Without
a Start hook it becomes eligible at its own turn in Starting, after its
Starting hook succeeds or is skipped. Eligibility need not form a prefix.
Failure in Started does not undo successful starts.

A startup failure or stop request prevents later startup hooks and the
command. Preserve eligibility earned by the current successful hook. Skip
the Started event if readiness has not been reached. Still raise Stopping
and Stopped, including when no service is eligible. An observer registered
after its event runs immediately once. Readiness observers can request a
stop before command admission.

## ML-4c — Explain the outcome

A stop request is cooperative and idempotent. The first request keeps its
optional application code. Record the first cause once, whether completion,
a request, startup failure or command failure. A later stop request or
cleanup failure cannot replace it. A failed hook or command is still a
failure if it also requested a stop.

Try every remaining eligible cleanup hook after a failure. Return the
failures in observation order, identifying the command or the service and
phase responsible. Report the final exit code separately from the first
cause. Usage or configuration errors take precedence with 2, then other
failures with 1, then the application code (0 through 255), otherwise 0.
The host returns control to its caller. A process adapter owns termination.

## ML-4d — Own dependencies

The application chooses providers at composition time. A consumer can use
a substitute with the same contract without changing its code. A service
lifetime starts on successful acquisition and ends after the owner finishes
using the dependency. Choose the owner explicitly.

- An application dependency belongs to one run. Operations share that
  instance, and a new run starts fresh.
- An operation dependency belongs to one invocation, including its cleanup.
- A worker dependency belongs to one logical worker across its operations.
  Its identity is independent of which thread executes the work. Workers
  may share an application dependency only with safe concurrent access.

A failed acquisition skips the dependent work and has nothing to release.
Release each successfully acquired dependency exactly once, dependents
before their dependencies. Finish workers before releasing their shared
owner. Independent workers have no relative release order. Preserve both
work and release errors and continue releasing outer dependencies. When
work observes cancellation and returns, the same cleanup rules apply.

The portable examples specify observable ownership. A binding may support
parallel execution independently of other bindings. A claim of parallel
execution needs target evidence of work on multiple threads in addition
to the logical worker example.

## ML-4e — Supervise work

A supervisor admits a command and its workers only after readiness. A
worker can finish independently. Command completion, an explicit stop,
caller cancellation or a failure of either kind of work starts shutdown.
Treat caller cancellation as a stop request. Signal active work to stop
cooperatively and skip work that has yet to enter. Join every admitted task
including its cleanup before announcing Stopping. Keep the first observed
cause and identify each failure by command, worker or shutdown phase.
A worker failure triggers shutdown even while the command is blocked.

Start one shutdown budget when the driver observes the first stop cause.
It covers draining work, all shutdown passes and the final event. Time
spent doing ordinary work before the stop does not consume it. Signal
expiry to cancellation-aware cleanup, record exhaustion once as a failure
and attempt all remaining eligible hooks. Preserve earlier failures and
the first cause. Always join work before returning, even if uncooperative
code delays return beyond the deadline.

## ML-4f — Handle process signals

An application can opt in to a process driver. Validate the configured
shutdown budget before starting work. An invalid budget is a configuration
error. A valid budget applies once across the shutdown described in ML-4e.

Observe interrupts and termination requests before admitting work. The first
observed signal requests cooperative shutdown. Record it separately even
if shutdown is already in progress. Later signals cannot replace it or
restart the budget. Keep the original stop cause and all failures. Return
130 for interrupt or 143 for termination in preference to the normal host
status, including a failure status. With no signal use the host status.
Release the signal watcher on every return path.

When lifecycle logging is enabled, make the phase, first cause, signal if
present, final code and failure stages available as structured properties.
Keep the portable scenarios independent of the operating system. A binding
claiming native signal support must additionally exercise real processes.

## Runtime capabilities

An embedded driver can accept an explicit stop without process signals.

These capabilities require separate target evidence. The
core examples in `conformance/kit/hosting.feature` exercise synchronous
runs. They do not establish signal handling, deadlines, worker supervision,
full identifier rules or a specific configuration discovery policy.

## Origins and ownership

The suite owns these portable requirements and example traces. They draw on
the MoonBit [add-host-lifecycle proposal](https://github.com/moonrockz/moon-lander/blob/2a50739a9cb49a6a52c3d0ee55b454008f9def91/openspec/changes/add-host-lifecycle/proposal.md)
and Scala [hosting contracts](https://github.com/moonrockz/moon-lander-scala/tree/51986eb286e6cdc4b3e67d409d5b9e4ab494a49d/modules/hosting-tck/src/main/scala/moonrockz/lander/hosting/tck).
Each binding owns its API, drivers, examples and test evidence. Change the
portable rule and shared case here before changing a binding's expectations.

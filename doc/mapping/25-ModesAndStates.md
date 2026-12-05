# Modes and States

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Data model](24-DataModel.md)

Arcadia distinguishes two concepts. A **mode** is a behavior expected from the system, in conditions it chooses; a **state** is a behavior undergone, imposed by the environment or by a change of the system itself. A machine holds modes only, or states only, never both; an element (system, component, actor, entity) can own several machines, active at the same time.

SysML v2 has `state` and `exhibit state`, but neither the distinction between modes and states, nor history, choice or entry and exit points.

## Library definition

The library does not type the modes and the states: they are plain SysML v2 states. It marks the **machine** with a metadata, so that the nature is stated once, where Arcadia states it.

```sysml
metadata def <modes> ModeMachine { :> annotatedElement : SysML::StateUsage; }
metadata def <undergoneStates> StateMachine { :> annotatedElement : SysML::StateUsage; }
```

A machine is written `#modes exhibit state '<name>' { ... }` or `#undergoneStates exhibit state '<name>' { ... }`.

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="ms-01"></a>MS-01 | Machine of modes, machine of states | `capellacommon::StateMachine` (the nature is the mode or state type of its states) | `Library` | `#modes exhibit state` or `#undergoneStates exhibit state`, owned by the component | A set of modes, or of states, of an element | The nature is stated once, on the machine, as in Arcadia (P3). The states stay standard SysML v2 states (P1, P2). Several machines of one element are several `exhibit state` (P1) |
| <a id="ms-02"></a>MS-02 | Mode, State | `capellacommon::Mode`, `capellacommon::State` | `Native` | `state <name>` inside the machine | A behavior expected (mode) or undergone (state) | The nature comes from the machine. Name, description and status follow the rules of [ArcadiaElement](01-ArcadiaElement.md) when the state is a usage owned by an element of the library (P1) |
| <a id="ms-03"></a>MS-03 | Sub-modes, sub-states, concurrent regions | `capellacommon::Region`, `State.ownedRegions` | `Native` | nested `state`; `parallel` for concurrent regions | Refinement of a mode or state; behaviors active at the same time | A single region is not an element: the states are directly in the machine or in the composite state (P1) |
| <a id="ms-04"></a>MS-04 | Initial and final pseudo-states | `capellacommon::InitialPseudoState`, `FinalState` | `Native` | `entry; then <state>;` and `then done;` | Where a machine or a composite state starts and ends | P1 |
| <a id="ms-05"></a>MS-05 | Choice | `capellacommon::ChoicePseudoState` | `Native` | several guarded transitions leaving the source state | A decision between several targets | The form of the choice is lost, the behavior is kept (P1, P4). A choice entered from an initial pseudo-state becomes a transient state named after the choice (`entry; then '<choice>';`), as the `dispatch` of MS-06, because `entry; then` has one target. Guards: see MS-10 |
| <a id="ms-06"></a>MS-06 | Deep history, shallow history | `capellacommon::DeepHistoryPseudoState`, `ShallowHistoryPseudoState` | `Native` | emulated: an enumeration attribute records the last sub-state of the composite state (in the `entry` of each sub-state), and a boolean attribute tells that the composite state is entered through its history. The transition to the history sets this boolean and targets the composite state, whose initial state is a transient `dispatch` state: guarded transitions lead to the last sub-state when resuming, to the initial sub-state otherwise. The `entry` of each leaf resets the boolean. Deep history: every composite state below has its enumeration and its `dispatch`; shallow history: only the composite state that owns the history | Resume a composite state where it was left | SysML v2 has no history (P1, P2). The emulation runs in simulation tools; it is the default treatment of a migration (P5). Without the boolean, a normal entry would resume the last sub-state too. A migration tool recognizes the generated `dispatch` transitions (from a state named `dispatch`, guarded) and does not confuse them with the transitions Capella leaves without trigger. Names written by a migration, as a convention (the standard does not name them): `enum def '<composite state> Modes'` (or `States`) in the package `Structure`, and, in the part, `'<composite state> last'` for the enumeration attribute and `'<composite state> resuming'` for the boolean |
| <a id="ms-07"></a>MS-07 | Transition | `capellacommon::StateTransition` | `Native` | `transition '<name>' first <source> accept <item> then <target>;` | A change of mode or of state | P1 |
| <a id="ms-08"></a>MS-08 | Trigger: functional exchange, exchange item | `StateTransition.triggers` (typed by `behavior::AbstractEvent`; here `fa::FunctionalExchange`, `information::ExchangeItem`) | `Native` | `accept <item>`, with `via <port>` when the item arrives through a component port; `accept <item>` without `via` for an event raised by the component itself | The decision that triggers a mode transition | The trigger of SysML v2 is an item. The item of the functional exchange is used; an exchange without item has one created, named after the exchange (see [OP-MS-ITEM](../ArcadiaLibraryMapping.md#op-ms-item)). A transition accepts one item: when an exchange carries several, the first one is accepted and the others are kept in the `doc` of the transition (`Other items of <exchange>: <items>`). A transition that has several triggers is written as several transitions, one per trigger, the following ones named `'<name> (2)'`, `'<name> (3)'`; a realization of a following perspective designates the first one (MS-15) (P1). The other kinds of trigger: MS-13, MS-20, MS-21, MS-22 |
| <a id="ms-09"></a>MS-09 | Trigger described in free text | `StateTransition.triggerDescription` | `Native` | `doc` of the transition | The trigger written by the modeler, when no event is given | Kept, never converted to an `accept` (not reliable) (P4) |
| <a id="ms-10"></a>MS-10 | Guard | `StateTransition.guard` | Deferred – [OP-CONSTRAINTS](../ArcadiaLibraryMapping.md#op-constraints) | none for now: the text is kept as `doc` of the transition | A condition on the state of the model | Same handling as the other constraints, to be decided with [OP-CONSTRAINTS](../ArcadiaLibraryMapping.md#op-constraints) |
| <a id="ms-11"></a>MS-11 | Effect | `StateTransition.effects` | `Native` | `do <action>` or `do send new <item>()` | A function or exchange realized by the transition | P1 |
| <a id="ms-12"></a>MS-12 | Function realized on entry, during, on exit | `State.entry`, `State.do`, `State.exit` | `Native` | `entry`, `do`, `exit` | Functions that the element performs | One of each per state in SysML v2: the following ones go in an `action` that performs them |
| <a id="ms-13"></a>MS-13 | Time event, change event | `capellacommon::TimeEvent`, `ChangeEvent` | Deferred – [OP-CONSTRAINTS](../ArcadiaLibraryMapping.md#op-constraints) | none for now: the kind and the text of the event are kept as `doc` of the transition | Triggers by time or by a change of value | Capella holds the expression of the event as a free text. `accept at`, `accept after` and `accept when` need a time instant, a duration or a Boolean expression: the text cannot be converted reliably. Same handling as the guard (MS-10). The modeler writes the event afterwards; the migration report lists the transitions concerned |
| <a id="ms-14"></a>MS-14 | Available in modes and states | `AbstractFunction.availableInStates`, `FunctionalChain.availableInStates`, `AbstractCapability.availableInStates` | `Native` | a function or a chain: `perform <function or chain> [0..*];`, written in the mode or state; a capability: `allocate <capability> to <mode or state>;`, written in the component | The elements that are available in a mode or a state, minimal form of Arcadia configuration | No new concept (P1). A `perform` in a state says that the action may be performed while the state is active, without launching it: `do` launches it (MS-12). `[0..*]` is the default multiplicity; it is written so that the reader does not understand that the action is always performed. A capability is an occurrence, not an action, and cannot be performed: it is allocated (see Decisions) |
| <a id="ms-15"></a>MS-15 | Realization of a mode, a state, a transition | `StateRealization`, `TransitionRealization` (Capella: realization links between perspectives) | `Native` | [Realization](15-Realization.md) between the states or the transitions | The mode or state of a perspective realizes that of the previous one | The ends of `Realization` are not typed, so it applies to plain states and transitions (P1, P6). A transition without name cannot be designated: when a realization of a following perspective must designate it, the migration names it after its source and target (`'idle to tracking'`), numbered when two transitions would share a name |
| <a id="ms-16"></a>MS-16 | Fork, join, terminate, entry and exit points | `ForkPseudoState`, `JoinPseudoState`, `TerminatePseudoState`, `EntryPointPseudoState`, `ExitPointPseudoState` | `Not translated – rarely used` | none | Pseudo-states of the UML state machine | Rarely used in the Capella models examined (P4). To confirm |
| <a id="ms-17"></a>MS-17 | Machine owned by a package, a class or an exchange item | `StateMachine` owned by an element other than a component | `Not translated – rarely used` | none | | Rarely used in the Capella models examined (P4). To confirm |
| <a id="ms-18"></a>MS-18 | Referenced states, involved states | `referencedStates`, `involvedStates` | `Derived` | none | Bookkeeping of the sub-states | Computed by tooling |
| <a id="ms-19"></a>MS-19 | Kind of a transition (internal, local, external) | `StateTransition.kind` | `Not translated – rarely used` | none | | Never filled in the Capella models examined (P4) |
| <a id="ms-20"></a>MS-20 | Trigger: function | `StateTransition.triggers` (`fa::AbstractFunction`) | `Native` | `accept <item>`, the item being created and named after the function | The realization of a function triggers the transition | The trigger of SysML v2 is an item, and Arcadia expects a trigger to be produced by a function and carried by an exchange: same handling as a functional exchange without item (see [OP-MS-ITEM](../ArcadiaLibraryMapping.md#op-ms-item)). No new concept (P1, P3) |
| <a id="ms-21"></a>MS-21 | Trigger: operation | `StateTransition.triggers` (`information::Operation`) | Deferred – [OP-MS-OPERATION](../ArcadiaLibraryMapping.md#op-ms-operation) | none for now: the name of the operation is kept as `doc` of the transition | The call of an operation triggers the transition | The operations of a class are mapped ([DATA-23](24-DataModel.md#data-23)), but how a transition refers to one is to be decided with [OP-MS-OPERATION](../ArcadiaLibraryMapping.md#op-ms-operation) |
| <a id="ms-22"></a>MS-22 | Trigger: function port, component exchange, event of a scenario | `StateTransition.triggers` (`fa::FunctionPort`, `fa::ComponentExchange`, `interaction::Event`) | `Not translated – rarely used` | none | | Allowed by the metamodel only: Capella does not offer them when a trigger is chosen, and its validation reports them (MDCHK_StateTransition_Trigger) (P4) |

## Example

[modes-states.sysml](../../examples/concepts/modes-states.sysml)

## Decisions

- The nature (mode or state) is on the machine, not on each state. This is a first approach: Arcadia does not say where the nature is stored, see [OP-MS-NATURE](../ArcadiaLibraryMapping.md#op-ms-nature).
- Transitions Capella leaves without trigger stay without trigger: the modeler completes them afterwards. The model carries no mark; the migration report lists, per machine, the transitions and the items that are missing. A transition without trigger fires when its source state completes, which is not what the modeler meant: the report must say it.
- Trigger descriptions in free text are kept as `doc` (MS-09). So are the change and time events, which Capella also holds as free text (MS-13), and the guards (MS-10).
- A transition accepts one item and has one trigger in SysML v2 (MS-08): the extra items are kept in `doc`, and each extra trigger becomes a transition of its own.
- A function that triggers a transition is written as an item named after the function (MS-20). The model does not say which element sends this item, nor whether it is sent when the function starts or when it ends: Arcadia speaks of the realization of the function and says no more. The same holds for the item of a functional exchange that the component produces itself (MS-08).
- "Available in" is written in two ways (MS-14). A function or a chain is an action: the mode or state performs it, with the multiplicity `[0..*]`. A capability is an occurrence, an ability and not a behavior, and cannot be performed: it is allocated to the mode or state. An allocation says that its target is responsible for realizing its source, which is wider than "available in"; it is kept because it adds no concept. A time slice of the capability linked to the mode or state was considered and set aside as too heavy for this need.
- A history is emulated (MS-06) so that a migrated machine behaves as in Capella when it is executed. A composite state with a history and no initial state has no target when it is resumed before any visit: the migration picks its first sub-state and reports it.

## Tooling requirements

- A machine holds modes only, or states only: rule of Arcadia, checked by tooling (as Capella does with DWF_SM_06 and DWF_SM_16).
- A component exchange between an actor and the system stays in the package `Structure`, as in Capella. Simulation tools that need the connection inside a part do not execute it (see below).

## SysML v2 limitations

- One `entry`, one `do` and one `exit` per state; an entry action and the initial sub-state share the same `entry`.
- No history, no choice, no entry or exit points.
- OpenSysML 0.13.0 does not instantiate a connection declared at package level, although the pilot implementation accepts it and the standard test models contain one.

## Open points

[OP-MS-NATURE](../ArcadiaLibraryMapping.md#op-ms-nature), [OP-MS-ITEM](../ArcadiaLibraryMapping.md#op-ms-item), [OP-MS-OPERATION](../ArcadiaLibraryMapping.md#op-ms-operation), [OP-CONSTRAINTS](../ArcadiaLibraryMapping.md#op-constraints) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

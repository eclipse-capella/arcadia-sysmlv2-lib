# Scenario

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Modes and States](25-ModesAndStates.md) | Next: [Replicable Elements](27-ReplicableElements.md)

## Library definition

```
	action def Scenario :> ArcadiaElement {
		private doc /* A generic Arcadia Scenario, used across all Arcadia engineering perspectives and for all kinds of scenarios
		 * (functional exchanges or behavioral exchanges between components, interfaces, functions, operational entities,
		 * operational activities): the time-ordered flow of exchanges between components or between functions,
		 * in the context of a capability. A scenario is owned by its capability. */
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="sc-01"></a>SC-01 | Scenario | `interaction::Scenario`, owned by a capability (`interaction::AbstractCapability.ownedScenarios`) | Library | `action def Scenario :> ArcadiaElement`, used as `action <name> : Scenario`, owned by the capability ([CAP-08](18-Capability.md#cap-08)) | The time-ordered flow of exchanges between components or between functions, in the context of a capability | P3: needed by Arcadia. P6: one concept for the five kinds of scenarios. P1: an action is the SysML v2 behavior, with flows, successions and control nodes |
| <a id="sc-02"></a>SC-02 | Lifeline of a component, an actor or an operational entity | `interaction::InstanceRole` whose `representedInstance` is a `cs::Part` | Native | `ref part <name> :> <component>;`, with the name of the component | A component that takes part in the scenario | P1: a reference to the part of the model; the lifeline inherits its ports and its allocated functions |
| <a id="sc-03"></a>SC-03 | Lifeline of a function or of an operational activity | `interaction::InstanceRole` whose `representedInstance` is a `fa::AbstractFunction` | Native | `perform action <name> references <function>;` | A function that takes part in the scenario | P1: same writing as an involved function of a Functional Chain ([FC-02](10-FunctionalChain.md#fc-02)) |
| <a id="sc-04"></a>SC-04 | Function displayed on the lifeline of a component | `interaction::StateFragment.relatedAbstractFunction` | Native | in the lifeline: `perform action :>> <function>;`; another execution of the same function: `perform action '<function> 2' :> <function>;`. A function allocated to a sub-component: the sub-component is redeclared in the lifeline, at each level, and the same rule applies in it: `part :>> <sub-component> { perform action :>> <function>; }` | The component realizes the function at this point of the time axis | P1: the lifeline inherits the functions allocated to the component; the redefinition places one on the time axis |
| <a id="sc-05"></a>SC-05 | Message that carries a functional exchange (an interaction in Operational Analysis) | `interaction::SequenceMessage` whose event `operation` is a `fa::FunctionalExchange` | Native | `flow <name> :> <exchange> from <end>.<port> to <end>.<port>;`, with the name of the exchange, numbered when the exchange is used several times. An end is a lifeline of a function, or `<lifeline of a component>.<function>` | A reference to a functional exchange, placed on the time axis | P1: same writing as a link of a Functional Chain ([FC-03](10-FunctionalChain.md#fc-03)): the flow specializes the exchange, so it designates it without ambiguity |
| <a id="sc-06"></a>SC-06 | Message that carries an exchange item of an interface | `interaction::SequenceMessage` whose event `operation` is a `cs::ExchangeItemAllocation` or an `information::ExchangeItem` | Native | one event for each end, in the lifelines: `event occurrence '<name> sent';` and `event occurrence '<name> received';`, then `message <name> of <exchange item> from <lifeline>.'<name> sent' to <lifeline>.'<name> received';` | An exchange item sent by a component to another one | P1: the native message, with its two events, as in the official examples |
| <a id="sc-07"></a>SC-07 | Message that carries a component exchange (a communication mean in Operational Analysis) | `interaction::SequenceMessage` whose event `operation` is a `fa::ComponentExchange` | Native | `interface <name> :> <component exchange> connect <lifeline>.<port> to <lifeline>.<port>;`, with the name of the exchange, numbered when used several times. When the message states an exchange item, its flow is written in the body, with the name of the feature of the port: `flow <feature> of <exchange item> from cp1.<feature> to cp2.<feature>;`. The order of the time axis ([SC-09](#sc-09)) is written on this flow | A reference to a behavioral exchange, placed on the time axis | P1: the usage specializes the exchange, so it designates it without ambiguity, as [SC-05](#sc-05) does |
| <a id="sc-08"></a>SC-08 | Return of a message | `interaction::SequenceMessage` with `kind = REPLY` | Native | a second message, in the reverse direction, written as [SC-06](#sc-06) and named `'<name of the call> return'`, with the exchange item of the call if it has one | The output of the exchange comes back to the caller | P1: a call and its return are two messages in SysML v2 |
| <a id="sc-09"></a>SC-09 | Order on the time axis | `interaction::Scenario.ownedInteractionFragments` (one ordered list) | Native | one succession from each element of the time axis to the next one: `succession first <a> then <b>;`. For a message that carries a component exchange, the element is the flow that the message owns: `<message>.<flow>` ([SC-07](#sc-07)). A mode or a state is not an element of the chain ([SC-15](#sc-15)) | The exchanges are ordered with respect to one another on a single time axis | P1: SysML v2 control flow, as [FC-05](10-FunctionalChain.md#fc-05). One total order, as in the method and in Capella |
| <a id="sc-10"></a>SC-10 | Fragment ALT, OPT | `interaction::CombinedFragment` with `operator = ALT` or `OPT`, `interaction::InteractionOperand` | Native | a `decide '<name>';` with one succession for each operand, and a `merge '<name> end';`. OPT: one succession goes straight to the `merge` | Alternative sequences of exchanges; an optional sequence | P1: SysML v2 control nodes, as the control nodes of a Functional Chain ([FC-05](10-FunctionalChain.md#fc-05)) |
| <a id="sc-11"></a>SC-11 | Fragment PAR, LOOP | `interaction::CombinedFragment` with `operator = PAR` or `LOOP` | Native | PAR: `fork '<name>';` and `join '<name> end';`. LOOP: an entry `merge '<name>';` and an exit `decide '<name> end';` with a succession back to the entry | Parallel sequences of exchanges; a repeated sequence | P1: as [FC-05](10-FunctionalChain.md#fc-05) |
| <a id="sc-12"></a>SC-12 | Guard of an operand | `interaction::InteractionOperand.guard` | Native | the guard of the succession that leaves the `decide`: `if <expression> then <step>;`, `else <step>;`. | The condition of the operand | P1: SysML v2 guard of a succession |
| <a id="sc-13"></a>SC-13 | Other operators | `interaction::CombinedFragment.operator` = `SEQ`, `STRICT`, `CRITICAL`, `NEG`, `ASSERT`, `IGNORE`, `CONSIDER`, `UNSET` | Not translated – legacy | none | Operators inherited from UML | SEQ and STRICT add nothing to the total order ([SC-09](#sc-09)). The content of a NEG fragment is not kept: it describes what must not happen |
| <a id="sc-14"></a>SC-14 | Reference to another scenario | `interaction::InteractionUse.referencedScenario` | Native | `perform action '<name of the scenario>' references <capability>.<scenario>;`, numbered when used several times | The referenced scenario takes place at this point of the time axis | P1: as a referenced chain ([FC-04](10-FunctionalChain.md#fc-04)) |
| <a id="sc-15"></a>SC-15 | Mode or state on the lifeline of a component | `interaction::StateFragment.relatedAbstractState` | Native | in the lifeline: `exhibit state <name> references '<machine>'.<state>;`, with the name of the mode or state, numbered when displayed several times. The element that follows it on the time axis also specializes `<lifeline>.<name>.timeEnclosedOccurrences` | The component is in the mode or the state at this point of the time axis: what follows happens during it | P1: the native statement that a part is in a state, and the Kernel feature that holds what happens during an occurrence |
| <a id="sc-16"></a>SC-16 | Mode or state on the lifeline of a function, or mode of a parent component | same as [SC-15](#sc-15) | Native | written as [SC-15](#sc-15) on a reference to the component that owns the mode, added to the scenario when it has no lifeline: `ref part <component> :> <component> { exhibit state ... }` | The component that owns the mode is in it | In the method a mode is displayed on a component. Capella offers on a function the modes in which the function is available |
| <a id="sc-17"></a>SC-17 | Realization of a scenario | `interaction::ScenarioRealization`, to a scenario of the previous engineering perspective | Library | `allocation : Realization allocate <realized scenario> to self;`, written in the realizing scenario, once for each realized scenario (see [REAL-01](15-Realization.md#real-01)) | The scenario realizes a scenario of the previous engineering perspective | A scenario is an `ArcadiaElement` usage |
| <a id="sc-18"></a>SC-18 | Realization of a scenario of the same engineering perspective | `interaction::ScenarioRealization`, between two scenarios of the same perspective | Not translated – tool data | none | Set by the Capella accelerator that creates a scenario of exchanges from a scenario of functions | `Realization` links two engineering perspectives |
| <a id="sc-19"></a>SC-19 | Exchange context of a message | `interaction::SequenceMessage.exchangeContext` | Native | `assert constraint 'exchange context' { <expression> }` in the body of the message | What is expected from the exchange in the context of the scenario | P1: as [FC-08](10-FunctionalChain.md#fc-08) |
| <a id="sc-20"></a>SC-20 | Exchanged items of a message | `interaction::SequenceMessage.exchangedItems` | Native | for [SC-05](#sc-05): one typed subset of the payload for each exchange item, owned by the flow (`ref item :> payload : <exchange item> [0..*];`), as for the exchange items of a functional exchange ([FE-06](11-FunctionalExchange.md#fe-06)); for [SC-07](#sc-07): the flow of the exchange item in the body | Among the exchange items of the exchange, those that the message is concerned with | P1. The subsets are a convention read by tooling: the message also inherits the exchange items that the exchange declares, and the language does not remove them |
| <a id="sc-21"></a>SC-21 | Diagram of a scenario | Sirius sequence diagrams (`ES`, `FS`, `IS`, `OES`, `OAS`) | Typing | a `view` typed by the view definition of the kind, owned by the scenario (see [VIEW-01](21-Views.md#view-01)) | The diagram of the scenario | The five view definitions specialize the standard `SequenceView` |
| <a id="sc-22"></a>SC-22 | Kind of a message (synchronous, asynchronous) | `interaction::SequenceMessage.kind` = `SYNCHRONOUS_CALL`, `ASYNCHRONOUS_CALL` | Not translated – no SysML v2 counterpart | none | Whether the sender waits for the return | A SysML v2 message is asynchronous. The order of the call, the return and what follows is kept by [SC-09](#sc-09) |
| <a id="sc-23"></a>SC-23 | Creation and destruction messages | `interaction::SequenceMessage.kind` = `CREATE`, `DELETE` | Not translated – legacy | none | A message creates or destroys the element of a lifeline | Inherited from UML; not described by the method |
| <a id="sc-24"></a>SC-24 | Timer | `interaction::ArmTimerEvent`, `interaction::CancelTimerEvent` | Deferred – [OP-SC-TIME](../ArcadiaLibraryMapping.md#op-sc-time) | none | A timer is armed or cancelled on a lifeline | The native form of a timer in a scenario is to be decided |
| <a id="sc-25"></a>SC-25 | Lost and found messages | `interaction::SequenceMessage` with one end | Not translated – legacy | none | A message from nowhere, or to nowhere | Inherited from UML; a SysML v2 message has two events or none |
| <a id="sc-26"></a>SC-26 | Duration between two points of the time axis | `interaction::ConstraintDuration` | Deferred – [OP-SC-TIME](../ArcadiaLibraryMapping.md#op-sc-time) | none | A duration, written as free text | The native form of a duration between two points of the time axis is to be decided |
| <a id="sc-27"></a>SC-27 | Pre-condition and post-condition | `interaction::Scenario.preCondition`, `postCondition` | Not translated – rarely used | none | Conditions before and after the scenario | As [CAP-06](18-Capability.md#cap-06). P4: expert judgment, to be confirmed |
| <a id="sc-28"></a>SC-28 | Execution | `interaction::Execution` | Not translated – tool data | none | The activation bar that Capella creates when a lifeline receives a message | Not a choice of the modeler; tooling can draw it from the messages |
| <a id="sc-29"></a>SC-29 | Lifeline of a shared data or of an event | `interaction::InstanceRole` whose `representedInstance` is a `cs::ExchangeItemInstance` | Deferred – [OP-SC-SHARED-DATA](../ArcadiaLibraryMapping.md#op-sc-shared-data) | none | An exchange item that components write, read or receive | To be designed if the use is confirmed |
| <a id="sc-30"></a>SC-30 | Lifeline of a role | `interaction::InstanceRole` whose `representedInstance` is an `oa::Role` | Not translated – replaced by definition/usage | none | A role that takes part in a scenario of operational entities | As the roles themselves ([COMP-10](05-Component.md#comp-10)) |
| <a id="sc-31"></a>SC-31 | Lifeline of a configuration item | `interaction::InstanceRole` whose `representedInstance` is a part typed by an `epbs::ConfigurationItem` | Native | `ref part <name> :> <configuration item>;`, as for a component ([SC-02](#sc-02)) | A configuration item that takes part in a scenario of interfaces | P1: a configuration item is a component (`ConfigurationItem :> Component`). Capella offers no message in a scenario of the EPBS, which has no interface and no exchange item: such a scenario has lifelines of configuration items, and may have fragments and references to other scenarios. The mapping defines no mode or state on such a lifeline, as a configuration item has no machine of modes or states (CI-11, in the EPBS section) |
| <a id="sc-32"></a>SC-32 | Kind of a scenario | `interaction::Scenario.kind` (`INTERFACE`, `DATA_FLOW`, `INTERACTION`, `FUNCTIONAL`) | Derived | computed from the lifelines, the messages and the engineering perspective | The kind of the scenario | The content tells the kind. A scenario without lifeline and without message does not tell it: its kind is then the one of its diagram ([SC-21](#sc-21)), when it has one |
| <a id="sc-33"></a>SC-33 | Merged | `interaction::Scenario.merged` | Not translated – tool data | none | Whether the scenario underwent a merge during a transition | Not a concept of the method |
| <a id="sc-34"></a>SC-34 | Gate | `interaction::Gate` (`interaction::Scenario.ownedFormalGates`) | Not translated – legacy | none |  | No tool of Capella creates it |
| <a id="sc-35"></a>SC-35 | Interface of a message | the `cs::Interface` that owns the `cs::ExchangeItemAllocation` of [SC-06](#sc-06) | Derived | computed from the interfaces provided and required by the ports of the two components, when a single one of them holds the exchange item | The interface in which the exchange item is used | The message carries the exchange item only. When several interfaces shared by the two components hold the exchange item, the interface cannot be deduced (see Decisions) |
| <a id="sc-36"></a>SC-36 | Lifelines covered by a fragment or by a reference to a scenario | `interaction::FragmentEnd.coveredInstanceRoles` | Derived | computed from the elements that the fragment or the referenced scenario contains | The lifelines that the box covers | A covered lifeline with no element in the box is not kept |
| <a id="sc-37"></a>SC-37 | Order of the lifelines | order of `interaction::Scenario.ownedInstanceRoles` | Not translated – out of library scope | none | The position of the lifelines in the diagram | Layout |

## Example

From [`examples/concepts/scenario.sysml`](../../examples/concepts/scenario.sysml), validated with the SysML v2 pilot implementation.

```
			// SC-01: a scenario, owned by its capability (CAP-08)
			// A scenario of functional exchanges between components
			action 'Read movement' : Scenario {
				// SC-17: the scenario realizes a scenario of the previous engineering perspective
				allocation : Realization allocate 'Track Movement (need)'.'Read movement' to self;
				attribute isMoving : Boolean;

				// SC-02: a lifeline of a component: a reference to the component
				ref part 'Optical Sensor Unit' :> system.'Optical Sensor Unit';
				ref part 'Mouse Controller' :> system.'Mouse Controller' {
					// SC-04: a function displayed on the lifeline, and a second execution of the same function
					perform action :>> 'Transform Raw Optical Data';
					perform action 'Transform Raw Optical Data 2' :> 'Transform Raw Optical Data';
					// SC-15: a mode displayed on the lifeline
					exhibit state tracking references 'Operating Modes'.tracking;
				}

				// SC-05: a message that carries a functional exchange: a flow that specializes the exchange,
				// between the function ports reached through the lifelines
				// SC-15: the message follows the mode on the time axis, so it happens during the mode
				flow 'Optical Data' :> 'Root Function'.'Optical Data', 'Mouse Controller'.tracking.timeEnclosedOccurrences
					from 'Optical Sensor Unit'.'Capture Movement'.'FOP 1' to 'Mouse Controller'.'Transform Raw Optical Data'.'FIP 2' {
					// SC-19: exchange context
					assert constraint 'exchange context' { isMoving }
				}
				// SC-05: the same exchange a second time
				flow 'Optical Data 2' :> 'Root Function'.'Optical Data'
					from 'Optical Sensor Unit'.'Capture Movement'.'FOP 1' to 'Mouse Controller'.'Transform Raw Optical Data 2'.'FIP 2';
				flow 'Motion Data' :> 'Root Function'.'Motion Data'
					from 'Mouse Controller'.'Transform Raw Optical Data'.'FOP 3' to 'Mouse Controller'.'Update Pointer Position'.'FIP 4';

				// SC-09: one total order: a succession from each element of the time axis to the next one
				succession first 'Optical Data' then 'Mouse Controller'.'Transform Raw Optical Data';
				succession first 'Mouse Controller'.'Transform Raw Optical Data' then 'ALT 1';
				// SC-10, SC-12: an ALT fragment, with a guard on its first operand
				decide 'ALT 1';
					if isMoving then 'Motion Data';
					else 'ALT 1 end';
				succession first 'Motion Data' then 'ALT 1 end';
				merge 'ALT 1 end';
				succession first 'ALT 1 end' then 'Optical Data 2';
				succession first 'Optical Data 2' then 'Mouse Controller'.'Transform Raw Optical Data 2';
				succession first 'Mouse Controller'.'Transform Raw Optical Data 2' then 'Control sensor';
				// SC-14: a reference to another scenario
				perform action 'Control sensor' references 'Control sensor';

				// SC-21: the diagram of the scenario
				view '[ES] Read movement' : ES {
					expose 'Optical Sensor Unit';
					expose 'Mouse Controller';
				}
			}
```

## Decisions

- **A scenario is an action**, owned by its capability ([CAP-08](18-Capability.md#cap-08)), and it keeps its Capella name, with its prefix. One definition, `Scenario`, serves the five kinds of scenarios ([P6](../ArcadiaLibraryMapping.md#design-principles)): the kind is told by the content ([SC-32](#sc-32)).
- **Lifelines are references.** A lifeline of a component is a `ref part` of the model, so that it inherits the ports and the functions of the component ([SC-02](#sc-02), [SC-04](#sc-04)); a lifeline of a function is a `perform action ... references` ([SC-03](#sc-03)), as an involved function of a Functional Chain.
- **A message is a usage that specializes the exchange it carries**, as the links of a Functional Chain do: a `flow` for a functional exchange ([SC-05](#sc-05)), an `interface` usage for a component exchange ([SC-07](#sc-07)). It names the exchange without ambiguity, even when several exchanges join the same ports. The message of an interface scenario is a native `message` that carries an exchange item, with its two events ([SC-06](#sc-06)). For a component exchange, the transfer is the flow that the interface usage owns: the order is written on this flow, since a succession between two interface usages would order the connections, not the transfers (TWE).
- **One total order.** The time axis is a single sequence, as in the method and in Capella: a succession from each element to the next one ([SC-09](#sc-09)). Two independent messages are a PAR fragment. The order of each lifeline is deduced. Two executions of the same function on a lifeline ([SC-04](#sc-04)) are two occurrences because the order separates them.
- **A mode or a state is not ordered, it encloses.** A succession from a state would say that the state has ended before the next element starts. A mode or a state displayed on a lifeline ([SC-15](#sc-15), [SC-16](#sc-16)) is therefore left out of the chain of successions, and the element that follows it on the time axis specializes the `timeEnclosedOccurrences` of the state: it happens during the state. This is the reading of a state invariant of a sequence diagram (TWE). Not retained: a constraint with `OccurrenceFunctions::isDuring` on the start of the element, which says the same thing but must be evaluated.
- **Fragments are written flat**, with control nodes, as in [FC-05](10-FunctionalChain.md#fc-05). The entry and exit nodes of a fragment are paired by their names, `'<name>'` and `'<name> end'`. The native boxes (`if`, `while`, `loop`) are not retained: the pilot implementation rejects them when the flows go between lifelines (pilot implementation only, to confirm with TWE).
- **A message and its return are two messages.** The return of a message is a second message in the reverse direction, named `'<name> return'`, ordered by a succession. The synchronous or asynchronous kind of a message is not translated ([SC-22](#sc-22)).
- **A mode is always written on the component that owns it** ([SC-15](#sc-15), [SC-16](#sc-16)): a mode displayed on a lifeline of a function, or of a sub-component, is written on a reference to the component that owns the mode.
- **Names.** The name of a message is the name of its exchange, numbered when the exchange is used several times (`'<name> 2'`). The same rule applies to the repeated functions of a lifeline, to the repeated references to a scenario, and to the repeated modes.
- **The interface of a message is not written** ([SC-35](#sc-35)): it is deduced from the interfaces that the ports of the two components provide and require ([IF-03](22-Interface.md#if-03)). The deduction has a single result when only one interface, provided by a port of one component and required by a port of the other, holds the exchange item. When several do, the interface of the message is not known in the model. A reference to it can be added later without breaking the models.
- **The relationship with the Functional Chains** is not changed: a scenario of functions is not a chain, and the two are not unified in this version ([OP-SCENARIOS](../ArcadiaLibraryMapping.md#op-scenarios)).
- Not retained: the use case; a message between ports, from which the exchange cannot be deduced; a native message plus a reference to the exchange, as a way to write [SC-05](#sc-05) and [SC-07](#sc-07) (a fallback, to show to TWE).
- **A scenario is not started by the model.** Like a function or a Functional Chain, a scenario is an action usage without multiplicity, so its multiplicity is `[0..*]`: it describes one possible use of the system in the context of its capability, and the scenarios of a capability are alternatives, not behaviors performed at the same time. A tool that executes the model chooses the scenario to play. Only the machines of modes and states are written with `[1]`, as the main behavior of their component.
- **Text that is not an expression.** A guard ([SC-12](#sc-12)) or an exchange context ([SC-19](#sc-19)) that Capella holds as free text, and that cannot be translated reliably into an expression, is kept as `doc` of the element that carries it, as for the modes and states. The scenario is then descriptive: its executable semantics is incomplete.

## Tooling requirements

- Tooling maintains the chain of successions when an element is inserted, deleted or moved, with the specialization of the element that follows a mode or a state ([SC-15](#sc-15)), and checks that it is complete and that its only cycles are those of the LOOP fragments ([SC-11](#sc-11)).
- Tooling pairs the entry and exit nodes of a fragment, and computes the lifelines that a fragment or a referenced scenario covers.
- Tooling computes the interface of a message ([SC-35](#sc-35)) and the kind of a scenario ([SC-32](#sc-32)). When neither the content nor a diagram tells the kind, the kind is unknown, and tooling says so.
- A scenario of functions can hold a reference to a component that only carries modes ([SC-16](#sc-16)).

## SysML v2 limitations

- A native box (`if`, `while`, `loop`) that holds flows between lifelines is rejected by the pilot implementation. The fragments are therefore written with control nodes (pilot implementation only; question to TWE: is it a rule of the language?).
- A message that carries a component exchange without stating an exchange item ([SC-07](#sc-07)) owns no flow: the succession then ends on the interface usage, and orders the connection, not a transfer. The order of such a message is descriptive ([OP-SC-SEMANTICS](../ArcadiaLibraryMapping.md#op-sc-semantics)).
- A mode or a state that is the last element of the time axis has no element to enclose: it is displayed on the lifeline, without a position in time. The element that follows a mode or a state must happen entirely during it ([SC-15](#sc-15)).
- A SysML v2 message has two events or none: lost and found messages have no counterpart ([SC-25](#sc-25)).

## Open points

[OP-SCENARIOS](../ArcadiaLibraryMapping.md#op-scenarios), [OP-SC-SHARED-DATA](../ArcadiaLibraryMapping.md#op-sc-shared-data), [OP-SC-SEMANTICS](../ArcadiaLibraryMapping.md#op-sc-semantics), [OP-SC-TIME](../ArcadiaLibraryMapping.md#op-sc-time) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

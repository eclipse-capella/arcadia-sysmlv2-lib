# SysML v2 Arcadia Library mappings

## Contents

- [Introduction](#introduction)
- [Purpose and audience](#purpose-and-audience)
- [How to read this document](#how-to-read-this-document)
- [Design principles](#design-principles)
- [Open points register](#open-points-register)
- [Candidates for an evolution of the method](#candidates-for-an-evolution-of-the-method)
- Concepts and mappings, with the prefix of their row identifiers
  1. [ArcadiaElement](mapping/01-ArcadiaElement.md) (`ELEM`) – example: [arcadia-element.sysml](../examples/concepts/arcadia-element.sysml)
  2. [ArcadiaPackage](mapping/02-ArcadiaPackage.md) (`PKGM`) – example: [arcadia-package.sysml](../examples/concepts/arcadia-package.sysml)
  3. [Default model structure](mapping/03-DefaultModelStructure.md) (`STRUCT`) – example: [default-structure.sysml](../examples/concepts/default-structure.sysml)
  4. [Packages](mapping/04-Packages.md) (`PKG`) – example: [packages.sysml](../examples/concepts/packages.sysml)
  5. [Component](mapping/05-Component.md) (`COMP`) – example: [component.sysml](../examples/concepts/component.sysml)
  6. [Node and Behavior Components](mapping/06-NodeAndBehaviorComponents.md) (`NODE`) – example: [node-behavior.sysml](../examples/concepts/node-behavior.sysml)
  7. [Deployment](mapping/07-Deployment.md) (`DEPL`) – example: [node-behavior.sysml](../examples/concepts/node-behavior.sysml)
  8. [Function](mapping/08-Function.md) (`FUNC`) – example: [function.sysml](../examples/concepts/function.sysml)
  9. [Function Port](mapping/09-FunctionPort.md) (`FPORT`) – example: [function.sysml](../examples/concepts/function.sysml)
  10. [Functional Chain](mapping/10-FunctionalChain.md) (`FC`) – example: [functional-chain.sysml](../examples/concepts/functional-chain.sysml)
  11. [Functional Exchange](mapping/11-FunctionalExchange.md) (`FE`) – example: [exchanges.sysml](../examples/concepts/exchanges.sysml)
  12. [Component Exchange](mapping/12-ComponentExchange.md) (`CE`) – example: [exchanges.sysml](../examples/concepts/exchanges.sysml)
  13. [Component Port](mapping/13-ComponentPort.md) (`CP`) – example: [exchanges.sysml](../examples/concepts/exchanges.sysml)
  14. [Exchange Allocation](mapping/14-ExchangeAllocation.md) (`EA`) – example: [exchanges.sysml](../examples/concepts/exchanges.sysml)
  15. [Realization](mapping/15-Realization.md) (`REAL`) – example: [realization.sysml](../examples/concepts/realization.sysml)
  16. [Exchange Item](mapping/16-ExchangeItem.md) (`EI`) – example: [exchange-item.sysml](../examples/concepts/exchange-item.sysml)
  17. [Requirements](mapping/17-Requirements.md) (`REQ`) – example: [requirements.sysml](../examples/concepts/requirements.sysml)
  18. [Capability](mapping/18-Capability.md) (`CAP`) – example: [capability.sysml](../examples/concepts/capability.sysml)
  19. [Mission](mapping/19-Mission.md) (`MIS`) – example: [capability.sysml](../examples/concepts/capability.sysml)
  20. [Property values](mapping/20-PropertyValues.md) (`PV`) – example: [property-values.sysml](../examples/concepts/property-values.sysml)
  21. [Views](mapping/21-Views.md) (`VIEW`) – example: [views.sysml](../examples/concepts/views.sysml)
  22. [Interface](mapping/22-Interface.md) (`IF`) – example: [interface.sysml](../examples/concepts/interface.sysml)
  24. [Data model](mapping/24-DataModel.md) (`DATA`) – example: [data-model.sysml](../examples/concepts/data-model.sysml)
  25. [Modes and States](mapping/25-ModesAndStates.md) (`MS`) – example: [modes-states.sysml](../examples/concepts/modes-states.sysml)
  26. [Scenario](mapping/26-Scenario.md) (`SC`) – example: [scenario.sysml](../examples/concepts/scenario.sysml)
  27. [Replicable Elements](mapping/27-ReplicableElements.md) (`REC`) – example: [replicable-elements.sysml](../examples/concepts/replicable-elements.sysml)
  28. [EPBS](mapping/28-EPBS.md) (`CI`) – example: [epbs.sysml](../examples/concepts/epbs.sysml)

## Introduction

Arcadia is a model-based systems engineering (MBSE) method. It guides engineers through the analysis, the design and the validation of complex systems, with a structured approach based on engineering perspectives. Capella is the open-source desktop modeling workbench that implements Arcadia: it provides dedicated diagrams, automation and methodological guidance to build consistent system architectures.

The Arcadia SysML v2 library provides an implementation of the Arcadia method in SysML v2. It captures the core Arcadia concepts, such as components, functions, exchanges and capabilities, in line with the SysML v2 language and its reuse mechanisms. Used with appropriate tooling, it brings to SysML v2 the abstraction, the simplification and the methodological guidance of Arcadia.

The definitions of the Arcadia concepts are those of the [Arcadia reference documents](https://mbse-capella.org/arcadia-reference.html) published on mbse-capella.org. When Capella differs from the method, the section of the concept says so.

This document is aligned with Arcadia SysML v2 library version 0.4.0.

## Purpose and audience

This document is the reference for the Arcadia SysML v2 library. For each Arcadia concept, as implemented in Capella, it states how the concept is expressed in SysML v2 with the library, why, and what is deliberately left out or not decided yet.

It is written for:

- modelers who build Arcadia models in SysML v2 with the library;
- tool providers who implement Arcadia support on top of a SysML v2 tool;
- teams who migrate Capella models to SysML v2.

## How to read this document

Each concept has its own file, always organized in the same way:

1. **Library definition**: the corresponding extract of `lib/arcadia.sysml`.
2. **Mapping**: a table with one row per Capella concept, property or relationship.
3. **Example**: a SysML v2 extract that uses the rows of the table.
4. **Decisions**, **Tooling requirements**, **SysML v2 limitations** and **Open points**: the explanations that do not fit in the table.

### The mapping table

| Column | Content |
| --- | --- |
| ID | Stable identifier of the row (for example `COMP-04`), to be used in issues, pull requests and tools. The prefix identifies the section (see Contents); sections refer to each other with it ("see the REAL section") |
| Capella concept | Name of the concept as the Capella user sees it |
| Capella metamodel | Class or feature of the Capella metamodel (for example `pa::PhysicalComponent.nature`) |
| Treatment | How the concept is handled, with one of the values below |
| In SysML v2 | The library element or the SysML v2 construct to use |
| Meaning | What the concept means in Arcadia |
| Rationale | Why this treatment was chosen, with a reference to the design principles (P1 to P6) |

### Treatment values

| Value | Meaning |
| --- | --- |
| `Library` | Defined in the library (definition, attribute or alias) |
| `Native` | A native SysML v2 construct is used as is; nothing is added to the library |
| `Derived` | Not stored in the model: computed by tooling from other elements |
| `Typing` | Expressed by the type of the element, not by a property |
| `Not translated – <reason>` | Decided: the concept is not reproduced. One reason for each row, among: `legacy` (kept for compatibility, obsolete or no longer used by the method), `rarely used` (very little used in real models; an expert judgement), `replaced by <mechanism>` (another construct of the mapping covers the need), `out of library scope` (outside what the library describes), `absent from the method` (possible in the tool, not described by Arcadia), `no SysML v2 counterpart` (the language has nothing to carry it), `tool data` (set or kept by a tool for its own use, not a choice of the modeler) |
| `Deferred – <open point>` | Not decided yet. The row refers to an entry of the open points register |

A concept that is `Not translated` or `Deferred` has no SysML v2 counterpart for now: the "In SysML v2" column reads "none".

### Examples

Every example of this document is taken from a model file of the `examples/concepts` folder, validated with the SysML v2 pilot implementation. The Contents and each section link to its file. Comments in the examples refer to the row identifiers of the mapping table. `examples/optical-mouse.sysml` remains the complete reference model.

### Terms

| Term | Meaning |
| --- | --- |
| Arcadia | The model-based systems engineering method |
| Capella | The desktop modeling workbench that implements Arcadia. "Capella" always designates this tool and its metamodel |
| Engineering perspectives | Operational Analysis (OA), System Analysis (SA), Logical Architecture (LA), Physical Architecture (PA) and EPBS |
| REC / RPL | Capella mechanism for reusing model elements: a Replicable Elements Collection (REC) and its Replicas (RPL) |
| Definition / usage | The SysML v2 pattern in which a definition (`part def`, `action def`…) is reused by usages (`part`, `action`…) |
| Tooling | Any tool that edits, displays or transforms models built with the library |

### Levels of conformance

A model built with the library can be assessed at three levels:

- **SysML v2**: the model follows the syntax and the semantics of the language, so that conforming tools can interpret its native semantics. The intent of the method is carried by the next level.
- **Arcadia**: the model also follows the rules of the method and the conventions of the library.
- **Execution**: the behavior is specified enough (triggers, guards, events, order of the exchanges) to be executed or analyzed without arbitrary assumptions.

The library aims at the three levels. The third one is only partly reached for now: an Arcadia model is first a description, and some behaviors cannot yet be executed as they are written, for example a state machine in which a trigger or a guard of the source model has not been formally written. A transition that has no trigger on purpose (initial, completion, `dispatch`) does not make a model incomplete. A model described here as not execution-ready is not protected against execution by a tool: this remains open. The Decisions of each section say what is executable, and the open points register lists what remains to be settled (see [OP-MS-INCOMPLETE](#op-ms-incomplete)).

## Design principles

These principles drive every design decision recorded in this document. They are listed in priority order: in case of conflict, the higher one wins.

- **P1 Standard SysML v2 usage first.** Our first priority is that Arcadia models built with this library are as close as possible to a standard use of SysML v2. We do not aim at a one-to-one transposition of Capella's implementation of Arcadia: we take the Arcadia methodology and look at how it is best and most efficiently implemented on a SysML v2 foundation.
- **P2 Interoperability.** One of the reasons for P1: the models must remain usable in other tools (simulation, analysis, verification, etc.).
- **P3 Minimal semantic layer.** The library adds only what is essential to Arcadia: the Arcadia Essential Core Concepts (Function, Component, Exchange…) and the few properties they need (for example `isActor`, `isHuman`). This layer exists so that users and tool providers can easily recognize and manipulate Arcadia models; it is kept minimal because every addition moves the models away from a standard use of SysML v2 (P1).
- **P4 Native Capella usage.** We do not reproduce, and do not migrate, concepts that are very rarely used or not used at all in native Capella.
- **P5 Migration.** Migrating Capella models to SysML v2 remains possible, even if it is harder than with a one-to-one mapping. It yields to P1 and P2.
- **P6 Generic concepts.** Generic concepts (Function, Component, Port) rather than engineering-perspective–specific ones, to ease tooling and the move or copy of elements between perspectives.

## Open points register

All the points that are not decided or not covered yet are listed here, and only here. The sections refer to them by their identifier.

| ID | Subject | Section | Owner | Issue |
| --- | --- | --- | --- | --- |
| <a id="op-epbs"></a>[OP-EPBS](mapping/28-EPBS.md#open-points) | EPBS: (1) the kinds of configuration items mix the place in the tree, the nature and the acquisition: keep them as one attribute, or separate them? (2) an item used in several places is a definition with one usage for each place, as with the "Reuse Configuration Item" tool of Capella, and an NDI item that refers by its name to an item described elsewhere is replaced by this reuse: does it cover the uses of the EPBS? (3) the realizations belong to the item, as in Capella, so every usage of it realizes the same physical elements: should an installed copy and a spare copy be able to realize different elements? | [EPBS](mapping/28-EPBS.md#open-points) | SLA, with TGS | [#83](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/83) |
| <a id="op-constraints"></a>[OP-CONSTRAINTS](mapping/01-ArcadiaElement.md#open-points) | Constraints attached to elements (free text, guards and time or change events of transitions, scenarios, pre and post conditions of capabilities) | [ArcadiaElement](mapping/01-ArcadiaElement.md#open-points), [Capability](mapping/18-Capability.md#open-points), [Modes and States](mapping/25-ModesAndStates.md#open-points) | SLA | — |
| <a id="op-rec"></a>[OP-REC](mapping/27-ReplicableElements.md#open-points) | Replicable elements: (1) is a replica that lags behind its REC on purpose a real need of projects (a change to a definition applies at once to all its usages)? (2) can the compliance modes be left out, Capella itself only checking Blackbox? (3) for a REC with several roots, no element groups the usages of one replica (REC-02): do projects need to identify them, and to tell the reused content from the relations that belong to the context of the replica? Where are the links between the roots of a REC defined, so that tooling can write them again in each replica? | [Replicable Elements](mapping/27-ReplicableElements.md#open-points) | SLA, with TGS | [#85](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/85) |
| <a id="op-phys"></a>[OP-PHYS](mapping/06-NodeAndBehaviorComponents.md#open-points) | Physical Links and Physical Ports of Node Components, Physical Paths; interfaces on physical ports (hardware interfaces), not covered yet | [Node and Behavior Components](mapping/06-NodeAndBehaviorComponents.md#open-points), [Interface](mapping/22-Interface.md#open-points) | SLA | — |
| <a id="op-scenarios"></a>[OP-SCENARIOS](mapping/26-Scenario.md#open-points) | Relationship of the scenarios with the Functional Chains: a scenario of functions is not a chain, and the two are not unified in this version (keep separate, merge or unify?) | [Scenario](mapping/26-Scenario.md#open-points), [Function](mapping/08-Function.md#open-points), [Capability](mapping/18-Capability.md#open-points) | SLA | [#80](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/80) |
| <a id="op-sc-shared-data"></a>[OP-SC-SHARED-DATA](mapping/26-Scenario.md#open-points) | Lifelines of a shared data or of an event in a scenario of interfaces: to be designed if the use is confirmed | [Scenario](mapping/26-Scenario.md#open-points) | SLA | [#80](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/80) |
| <a id="op-sc-semantics"></a>[OP-SC-SEMANTICS](mapping/26-Scenario.md#open-points) | The order of a scenario is written with successions between transfers. A message that carries a component exchange without stating an exchange item ([SC-07](mapping/26-Scenario.md#sc-07)) owns no flow, so its succession ends on a connection: how to write its position in time? Sequence views are still being revised at the OMG | [Scenario](mapping/26-Scenario.md#open-points) | SLA, with TWE | [#80](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/80) |
| <a id="op-sc-time"></a>[OP-SC-TIME](mapping/26-Scenario.md#open-points) | Timers and durations of a scenario ([SC-24](mapping/26-Scenario.md#sc-24), [SC-26](mapping/26-Scenario.md#sc-26)): written as free text in Capella; their native SysML v2 form is to be decided | [Scenario](mapping/26-Scenario.md#open-points) | SLA | [#80](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/80) |
| <a id="op-routing"></a>[OP-ROUTING](mapping/08-Function.md#open-points) | Routing functions (Duplicate, Split, Gather, Route, Select) translated to control nodes: the syntax is accepted by the pilot implementation, but (1) the ends of a `FunctionalExchange` are typed `Function` and a control node is not a `Function`, and (2) there is no obvious place for the condition of a Route or Select function when the node only routes data flows. Alternative: keep them as ordinary functions | [Function](mapping/08-Function.md#open-points) | SLA | — |
| <a id="op-phys"></a>[OP-PHYS](mapping/06-NodeAndBehaviorComponents.md#open-points) | Physical Links and Physical Ports of Node Components, Physical Paths | [Node and Behavior Components](mapping/06-NodeAndBehaviorComponents.md#open-points) | SLA | — |
| <a id="op-scenarios"></a>[OP-SCENARIOS](mapping/08-Function.md#open-points) | Scenarios, and their relationship with Functional Chains (keep separate, merge or unify?) | [Function](mapping/08-Function.md#open-points) | SLA | — |
| <a id="op-routing-condition"></a>[OP-ROUTING-CONDITION](mapping/08-Function.md#open-points) | Condition of a Route or Select function ([FUNC-04](mapping/08-Function.md#func-04)): a function has no native place for it; a candidate is a constraint feature defined on `RouteFunction` and `SelectFunction`, redefined in the function | [Function](mapping/08-Function.md#open-points) | SLA | [#70](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/70) |
| <a id="op-items"></a>[OP-ITEMS](mapping/09-FunctionPort.md#open-points) | One exchange item for each functional exchange is the rule for new models; several exchange items are kept for migrated models only ([FE-06](mapping/11-FunctionalExchange.md#fe-06)). To be confirmed: can this writing be removed, a migration then splitting such an exchange into one exchange for each exchange item? And should a function port also carry a single exchange item ([FPORT-04](mapping/09-FunctionPort.md#fport-04))? See [ME-ITEMS](#me-items) | [Function Port](mapping/09-FunctionPort.md#open-points), [Functional Exchange](mapping/11-FunctionalExchange.md#open-points) | SLA, with TGS | — |
| <a id="op-fc-junction"></a>[OP-FC-JUNCTION](mapping/10-FunctionalChain.md#open-points) | A link between two involvements of the same Function gives no succession: to be validated | [Functional Chain](mapping/10-FunctionalChain.md#open-points) | SLA, with TWE | — |
| <a id="op-fc-repeat"></a>[OP-FC-REPEAT](mapping/10-FunctionalChain.md#open-points) | A chain that references the same chain several times is not handled | [Functional Chain](mapping/10-FunctionalChain.md#open-points) | SLA | — |
| <a id="op-fc-trace"></a>[OP-FC-TRACE](mapping/10-FunctionalChain.md#open-points) | Capella trace objects of Functional Chains (control flow): is the solution based on successions sufficient? | [Functional Chain](mapping/10-FunctionalChain.md#open-points) | SLA | — |
| <a id="op-fc-context"></a>[OP-FC-CONTEXT](mapping/10-FunctionalChain.md#open-points) | "Exchange Context" property of the Functional Chain Involvement Link | [Functional Chain](mapping/10-FunctionalChain.md#open-points) | SLA | — |
| <a id="op-fc-kind"></a>[OP-FC-KIND](mapping/10-FunctionalChain.md#open-points) | Kind field of Functional Chains (SIMPLE, COMPOSITE, FRAGMENT): probably rarely used, to be confirmed | [Functional Chain](mapping/10-FunctionalChain.md#open-points) | SLA | — |
| <a id="op-fc-components"></a>[OP-FC-COMPONENTS](mapping/10-FunctionalChain.md#open-points) | Derived relationship giving the components involved in a Functional Chain | [Functional Chain](mapping/10-FunctionalChain.md#open-points) | SLA | — |
| <a id="op-ce-kind"></a>[OP-CE-KIND](mapping/12-ComponentExchange.md#open-points) | Kind of a Component Exchange (ASSEMBLY, DELEGATION, FLOW) and delegation | [Component Exchange](mapping/12-ComponentExchange.md#open-points) | SLA | [#34](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/34) |
| <a id="op-port-dir"></a>[OP-PORT-DIR](mapping/13-ComponentPort.md#open-points) | Direction of a Component Port: stored, computed or used as a check? | [Component Port](mapping/13-ComponentPort.md#open-points) | SLA | — |
| <a id="op-port-alloc-type"></a>[OP-PORT-ALLOC-TYPE](mapping/13-ComponentPort.md#open-points) | `allocatedFunctionPorts` of `ComponentPort` is typed by `ExchangeItem`: its name says function ports, its type says exchange items. Rename it, retype it, or keep it? | [Component Port](mapping/13-ComponentPort.md#open-points) | SLA | — |
| <a id="op-interfaces"></a>[OP-INTERFACES](mapping/13-ComponentPort.md#open-points) | Interfaces, provided and required interfaces, and their impact on Component Ports | [Component Port](mapping/13-ComponentPort.md#open-points) | SLA | — |
| <a id="op-data-realization"></a>[OP-DATA-REALIZATION](mapping/24-DataModel.md#open-points) | The realization of classes, types and enumerations is not translated ([DATA-28](mapping/24-DataModel.md#data-28)). To be confirmed: are these realizations used in real projects, and for what? | [Data model](mapping/24-DataModel.md#open-points) | SLA, with TGS | [#100](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/100) |
| <a id="op-data-usage"></a>[OP-DATA-USAGE](mapping/24-DataModel.md#open-points) | Three data concepts are not translated: unions and variants ([DATA-18](mapping/24-DataModel.md#data-18)), keys of classes ([DATA-26](mapping/24-DataModel.md#data-26)) and the referenced properties of exchange item elements ([EI-09](mapping/16-ExchangeItem.md#ei-09)). To be confirmed: are they used in real projects, and for what? | [Data model](mapping/24-DataModel.md#open-points), [Exchange Item](mapping/16-ExchangeItem.md#open-points) | SLA, with TGS | [#96](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/96) |
| <a id="op-data-units"></a>[OP-DATA-UNITS](mapping/24-DataModel.md#open-points) | The units of a Capella model are free text, and a migration converts only the units whose name is exactly that of a unit of the standard libraries ([DATA-27](mapping/24-DataModel.md#data-27)). To be confirmed: (1) which unit names real models use (for example "Hr" and "Mn" for hour and minute), to extend the conversion; (2) a unit that is not converted is declared without dimension or conversion (`unitPowerFactors`, `unitConversion`), so tools cannot compute with it: should its dimension be written when it is known? | [Data model](mapping/24-DataModel.md#open-points) | SLA, with TGS | [#100](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/100) |
| <a id="op-mechanism"></a>[OP-MECHANISM](mapping/16-ExchangeItem.md#open-points) | The exchange mechanism is stated by each exchange, not by the exchange item ([EI-02](mapping/16-ExchangeItem.md#ei-02)). To be confirmed: (1) is it acceptable for the method? (2) An exchange item defined before any exchange carries it, or used only in interfaces, scenarios or triggers, has no exchange that states its mechanism: how is its mechanism kept (for instance to define the interfaces of a component before its functions)? The mechanism definitions set the native features of the transfer (`isInstant`, `isMove`, `isPush`, see [EI-02](mapping/16-ExchangeItem.md#decisions)). See [ME-MECHANISM](#me-mechanism) | [Exchange Item](mapping/16-ExchangeItem.md#open-points), [Functional Exchange](mapping/11-FunctionalExchange.md#open-points), [Component Exchange](mapping/12-ComponentExchange.md#open-points) | SLA, with TGS | [#94](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/94) |
| <a id="op-ei-placement"></a>[OP-EI-PLACEMENT](mapping/16-ExchangeItem.md#open-points) | Exchange items can be defined in the `Interfaces` package or in the `Data` package, and the `Interfaces` package is recommended for a new model (see the [decisions](mapping/16-ExchangeItem.md#decisions)). To be confirmed: is `Interfaces` the place that the practice of the method recommends, and should one place be required? | [Exchange Item](mapping/16-ExchangeItem.md#open-points), [Default model structure](mapping/03-DefaultModelStructure.md#struct-06), [Packages](mapping/04-Packages.md#pkg-03) | SLA, with TGS | [#97](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/97) |
| <a id="op-ms-nature"></a>[OP-MS-NATURE](mapping/25-ModesAndStates.md#open-points) | Where the nature (mode or state) is stored: on the machine, as now, or on each state? Arcadia says that a machine holds modes only or states only, not how this is stored | [Modes and States](mapping/25-ModesAndStates.md#open-points) | SLA, with TGS | [#82](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/82) |
| <a id="op-ms-item"></a>[OP-MS-ITEM](mapping/25-ModesAndStates.md#open-points) | Trigger functional exchanges without exchange item (most of them in Capella models) and trigger functions: create an item named after the exchange or the function, or leave the trigger to the modeler? Depends on the [data model](mapping/24-DataModel.md) | [Modes and States](mapping/25-ModesAndStates.md#open-points) | SLA, with TWE | [#82](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/82) |
| <a id="op-ms-operation"></a>[OP-MS-OPERATION](mapping/25-ModesAndStates.md#open-points) | Trigger by the call of an operation ([MS-21](mapping/25-ModesAndStates.md#ms-21)): the operations of a class are mapped ([DATA-23](mapping/24-DataModel.md#data-23)), but how a transition refers to one is not decided | [Modes and States](mapping/25-ModesAndStates.md#open-points) | SLA | [#82](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/82) |

## Candidates for an evolution of the method

SysML v2 sometimes allows more than Arcadia does, and sometimes less. The library follows Arcadia strictly. The cases below are recorded for a future discussion on the evolution of the method; until then, the Arcadia rule applies.

| ID | Subject | In Arcadia | In SysML v2 | Section | Owner |
| --- | --- | --- | --- | --- | --- |
| <a id="me-inout"></a>[ME-INOUT](mapping/09-FunctionPort.md#decisions) | `inout` parameters on functions | A function port is either an input port or an output port | A parameter of an action can be `in`, `out` or `inout` | [Function Port](mapping/09-FunctionPort.md#decisions) | SLA |
| <a id="me-items"></a>[ME-ITEMS](mapping/09-FunctionPort.md#decisions) | One exchange item for each function port and for each functional exchange | A function port can carry several exchange items, which may go through, not necessarily together. A single exchange item is recommended on each functional exchange; Capella allows several | An action parameter has a single type and a flow declares a single payload type: several exchange items are written with a convention of this mapping ([FPORT-04](mapping/09-FunctionPort.md#fport-04), [FE-06](mapping/11-FunctionalExchange.md#fe-06)). With one exchange item for each function port and for each functional exchange, the models would be standard SysML v2, read by any tool; one port of Capella would become several ports, and one exchange several exchanges. This mapping already makes one exchange item for each functional exchange the rule for new models | [Function Port](mapping/09-FunctionPort.md#decisions), [Functional Exchange](mapping/11-FunctionalExchange.md#decisions) | SLA |
| <a id="me-mechanism"></a>[ME-MECHANISM](mapping/16-ExchangeItem.md#decisions) | Exchange mechanism on the exchange | The exchange mechanism (Flow, Event, Operation, Shared Data) is a property of the exchange item: it is the same wherever the exchange item is carried | The way something is transferred is a property of the flow, with native settings (instantaneous transfer, payload moved or left at the source, transfer pushed or not). In the library each exchange states its mechanism ([EI-02](mapping/16-ExchangeItem.md#ei-02)); tooling reports the exchanges that carry the same exchange item with different mechanisms | [Exchange Item](mapping/16-ExchangeItem.md#decisions) | SLA, with TGS |

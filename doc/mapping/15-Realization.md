# Realization

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Exchange Allocation](14-ExchangeAllocation.md) | Next: [Exchange Item](16-ExchangeItem.md)

## Library definition

```
    allocation def Realization :> ArcadiaElement {
	    private doc /* A generic Arcadia Realization, used across all Arcadia engineering perspectives and for all kinds of
	     * Arcadia elements: an element (realizing) realizes an element of the previous engineering perspective (realized).
	     * A Realization is owned by the realizing element, and is written
	     * 'allocation : Realization allocate <realized element> to self;'.
	     * The 'realizes' and 'is realized by' navigations are derived by tooling and are not stored.
	     * The ends are not typed: a Realization also links elements that are not Arcadia elements of the library, such as
	     * the modes and states of a machine (see the MS section of the mapping). Checking that the two ends are of the
	     * same kind is left to tooling; a configuration item is the exception: it realizes physical components,
	     * physical links and physical ports. */
        end realized;
        end realizing;
    }
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="real-01"></a>REAL-01 | Realization of an element by an element of the next engineering perspective | the realization classes, one per kind of element: `fa::FunctionRealization`, `cs::ComponentRealization`, `fa::FunctionalExchangeRealization`, `fa::ComponentExchangeRealization`, `fa::FunctionalChainRealization`, `information::PortRealization`, `interaction::AbstractCapabilityRealization`, `epbs::PhysicalArtifactRealization` (see [CI-06](28-EPBS.md#ci-06))…; owned by the realizing element | Library | `allocation def Realization :> ArcadiaElement`, used as `allocation : Realization allocate <realized element> to self;` in the realizing element | Traceability between engineering perspectives: an element realizes one or several elements of the previous perspective (SA realizes OA, LA realizes SA, PA realizes LA) | P1: allocation is the standard way to relate an abstract architecture to a more concrete one. P3: one single definition for all kinds of elements |
| <a id="real-02"></a>REAL-02 | Realized element | `modellingcore::AbstractTrace.targetElement` | Library | `end realized` (source of the allocation), not typed | The element of the previous perspective | P1 |
| <a id="real-03"></a>REAL-03 | Realizing element | `modellingcore::AbstractTrace.sourceElement` | Library | `end realizing` (target of the allocation), not typed | The element of this perspective | P1 |
| <a id="real-04"></a>REAL-04 | Realized and realizing elements of an element | derived references of each class (`realizedXxx`, `realizingXxx`) | Derived | computed from the `Realization` allocations | Navigation in both directions | The link is stored once, as in Capella |
| <a id="real-05"></a>REAL-05 | Transition trace | `capellacommon::TransfoLink` | Not translated – out of library scope | none | Technical trace set by the Capella transition tools on a created element that has no realization class of its own (allocation, involvement, part, region, property, content of a scenario…), and read when a transition is run again | Not a link of the method: a trace of a tool. P3 |
| <a id="real-06"></a>REAL-06 | Identifier of the transition | `capellacore::KeyValue` with the key `TransfoUID`, owned by a transition trace | Not translated – legacy | none | Identifier of the transformation that created the trace | No longer written nor read by the current versions of Capella |
| <a id="real-07"></a>REAL-07 | Realization of a function port | `information::PortRealization`, owned by the function port | Deferred – [OP-PORT-REAL](../ArcadiaLibraryMapping.md#op-port-real) | none | A function port realizes a function port of the previous engineering perspective. A transition creates the link, and it can be edited | A function port is a parameter of the action. A `Realization` owned by the parameter and ending on `self` designates the exchanged item, not the parameter. A `Realization` owned by the function and ending on the parameter is accepted by the pilot implementation, but no official example uses it. Whether the method keeps the port realization links is asked to the owner of the method |

## Example

From [`examples/concepts/realization.sysml`](../../examples/concepts/realization.sysml), validated with the SysML v2 pilot implementation.

```
				// REAL-01 to REAL-03: a logical function realizes a system function
				action 'Capture Movement' : Function {
					allocation : Realization allocate SA::Functions::'Root Function'.'Move Cursor' to self;
				}
				// A system function can be realized by several logical functions
				action 'Transform Raw Optical Data' : Function {
					allocation : Realization allocate SA::Functions::'Root Function'.'Move Cursor' to self;
				}
```

```
			// REAL-01: the same allocation for a component
			part system : Component {
				allocation : Realization allocate SA::Structure::system to self;
			}
```

## Decisions

- **Why an allocation.** The SysML v2 reference models use allocation to link an abstract architecture to a more concrete one. An allocation is a first-class element: it can be named, documented, carry a status and be navigated by tools, which a plain reference cannot. It migrates one-to-one from a Capella realization object. The other candidate, a `dependency` with the standard `#refinement` metadata, was not retained: a refinement is not exactly a realization.
- **One single `Realization`.** Capella has more than twenty realization classes, one per kind of element. They are not reproduced: the library stays light; each specialization would have to be known, created, displayed and migrated by tooling; and the information they carry is redundant with the types of the two ends. The Capella class is deduced from the types of the ends.
- **Ownership (general rule for all Arcadia allocations).** An allocation is owned by the element that owns the corresponding trace in Capella: the realizing element for a `Realization`, the component exchange for an `ExchangeAllocation`, the hosting component for a `Deployment`. The owner is designated by `self`.
- **Use of `self`.** `self` is a feature of the SysML v2 system libraries and always means the element itself, whether the owner is a usage or a definition; nothing in the language forbids the owner of an allocation from being one of its ends. This convention has been confirmed valid by a SysML v2 expert review; it has no precedent in the official examples. Alternative not retained: owning the allocation in the parent element and designating both elements by name or feature chain, at the cost of no longer storing the allocation in the element that owns it in Capella.
- **Direction.** Arcadia says "the logical function realizes the system function". SysML v2 writes `allocate <system function> to <logical function>`: the abstract element is allocated to the concrete one. This is the opposite of the Capella trace, whose source is the realizing element.
- **Many-to-many.** A realizing element can have several `Realization` allocations, one per realized element, and an element can be realized by several elements.
- **Untyped ends.** The ends were typed by `ArcadiaElement`. They are not any more: Capella also realizes modes, states and transitions, which are plain SysML v2 states and transitions in the library (see [MS-15](25-ModesAndStates.md#ms-15)). Typing them by `ArcadiaElement` would force a library type on every state. The kind of the ends is checked by tooling (see below). This is a breaking change of the library rule: it widens what a `Realization` can link.
- **Realization of a definition.** `allocate` links usages, so it cannot link two definitions. The realization of an exchange item, which is a definition, is an allocation definition that specializes `Realization` ([EI-05](16-ExchangeItem.md#ei-05)). The realization of the other data definitions is not translated ([DATA-28](24-DataModel.md#data-28)).
- **Status and property values.** A Capella realization has no name, but it has a status and property values: they are kept, as the allocation is an `ArcadiaElement`.
- **Realization between architectures.** Capella also creates realization links between the architectures themselves (`ctx::OperationalAnalysisRealization`, `la::SystemAnalysisRealization`, `pa::LogicalArchitectureRealization`, `epbs::PhysicalArchitectureRealization`). They are not translated: a `Realization` links Arcadia elements, not packages, and the order of the engineering perspectives already gives this information.
- **Transition traces.** A Capella transition sets a realization on the elements that have a realization class, and a generic trace (`TransfoLink`) on all the other elements it creates, to find them again when the transition is run again. These traces are not translated ([REAL-05](#real-05)): Arcadia relates the elements of two perspectives by realization links, and a transition trace is a technical element, hidden from the user by default in Capella. It is not a `Realization` either: it would relate elements that are not Arcadia elements and would appear in the realized and realizing elements. Most of these traces can be computed from the `Realization` of the elements they relate (an allocation of a function to a component, from the realizations of the function and of the component), and the others stay available in the Capella model through the identifiers kept in `aliasIds` (see [ELEM-10](01-ArcadiaElement.md#elem-10)).
- The allocation of function ports to component ports is not a `Realization`: it is a `FunctionPortAllocation` (see [CP-04](13-ComponentPort.md#cp-04)), and the allocation of a component port to a physical port is a `ComponentPortAllocation` (see [PHYS-02](23-PhysicalLinksAndPaths.md#phys-02)).
- **Ports.** A component port and a physical port are port usages, which cannot own an allocation. A function port is a parameter, and `self` in a parameter designates the exchanged item. The realization of the three kinds of ports is not covered yet (see [REAL-07](#real-07) and [OP-PORT-REAL](../ArcadiaLibraryMapping.md#op-port-real)).
- Nested allocations (the allocation of a parent function containing the allocations of its children) are accepted by the pilot implementation but are not used: their semantics has not been verified.

## Tooling requirements

- [REAL-04](#real-04): the realized and realizing elements of an element are computed from the allocations, for its properties and for traceability views. Labels keep the Arcadia vocabulary (Realized, Realizing).
- The consistency of the ends (a function realizes a function, a component a component, a mode or a state a mode or a state…) is a validation rule. The library no longer checks that an end is an Arcadia element.

## SysML v2 limitations

- An element cannot be designated by its simple name from inside itself (the pilot implementation answers "Must be an accessible feature"), and a feature chain from the enclosing element breaks when the element is renamed, moved or copied. `that` designates the featuring instance (the parent), not the element itself. This is why `self` is used.
- The pilot implementation does not check the types of the ends of an allocation. This is why the check is left to tooling, with or without the typing of the ends.

## Open points

[OP-PORT-REAL](../ArcadiaLibraryMapping.md#op-port-real) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

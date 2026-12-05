# Component Exchange

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Functional Exchange](11-FunctionalExchange.md) | Next: [Component Port](13-ComponentPort.md)

## Library definition

```
    interface def ComponentExchange :> ArcadiaElement {
    	private doc /* A generic Component Exchange, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
    	 * Functional Exchanges are allocated to a Component Exchange with ExchangeAllocation usages
    	 * (see ExchangeAllocation); the list of allocated Functional Exchanges is derived by tooling.
    	 * The Exchange Items conveyed by a Component Exchange are given by the flows it owns, one for each Exchange Item,
    	 * between the directed features of its two ports: 'flow of <exchange item> from cp1.<feature> to cp2.<feature>;'. */
        end cp1 : ComponentPort;
        end cp2 : ComponentPort;
    }
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="ce-01"></a>CE-01 | Component Exchange; Communication Mean in Operational Analysis | `fa::ComponentExchange`, `oa::CommunicationMean` | Library | `interface def ComponentExchange :> ArcadiaElement`, used as `interface x : ComponentExchange connect <port> to <port>`, owned by the nearest common ancestor of its two components | A possible interaction between two behavioral components, that transmits exchange items through their ports. Called "behavioral exchange" in Arcadia | P1: a component exchange is an interface between two ports |
| <a id="ce-02"></a>CE-02 | Source port | derived `fa::ComponentExchange.sourcePort` | Library | `end cp1 : ComponentPort` | The port from which the exchange starts | P1 |
| <a id="ce-03"></a>CE-03 | Target port | derived `fa::ComponentExchange.targetPort` | Library | `end cp2 : ComponentPort` | The port where the exchange ends | P1 |
| <a id="ce-04"></a>CE-04 | Conveyed exchange items | `modellingcore::AbstractInformationFlow.convoyedInformations` | Native | one flow for each exchange item, owned by the component exchange, between the features of its two ports ([CP-03](13-ComponentPort.md#cp-03)): `flow of <exchange item> from cp1.<feature> to cp2.<feature>;` | The exchange items conveyed by the component exchange | P1: flows owned by an interface are the standard way to say what goes through a connection between two ports |
| <a id="ce-05"></a>CE-05 | Allocated functional exchanges | derived `fa::ComponentExchange.allocatedFunctionalExchanges` | Derived | the `ExchangeAllocation` usages owned by the component exchange (see the EA section) | The functional exchanges allocated to the component exchange | The link is stored once, as an allocation, as in Capella |
| <a id="ce-06"></a>CE-06 | Kind (Assembly, Delegation, Flow) | `fa::ComponentExchange.kind` | Not translated – legacy | none | Kind of the component exchange, inherited from the UML connector kinds | Arcadia has behavioral exchanges and delegation links, not kinds of exchanges. A delegation is expressed by [CE-08](#ce-08); the distinction between Assembly and Flow is not reproduced (see Decisions) |
| <a id="ce-07"></a>CE-07 | Component exchange categories | `fa::ComponentExchangeCategory` (derived: `fa::ComponentExchange.categories`) | Library | `ExchangeCategory`, the definition used for functional exchanges ([FE-05](11-FunctionalExchange.md#fe-05)): `metadata x : ExchangeCategory about <exchange>, <exchange>;`, owned by the `Structure` package of the engineering perspective | A named group of component exchanges, shown as a single link in synthetic views | P3: one definition for all the categories |
| <a id="ce-08"></a>CE-08 | Delegation | `fa::ComponentExchange` with `kind = DELEGATION` (derived: `fa::ComponentPort.delegatedComponentPorts`, `delegatingComponentPorts`) | Native | one binding for each exchange item of the port: `bind <port of the component>.<feature> = <sub-component>.<port>.<feature>;`, owned by the component. Between two ports that carry no exchange item yet: `bind <port of the component> = <sub-component>.<port>;` | A port of a component is delegated to a port of one of its sub-components | P1: a binding connector is the standard way to delegate a port, as in the Annex A model of the specification. Nothing is added to the library |
| <a id="ce-09"></a>CE-09 | Exchange mechanism | `information::ExchangeItem.exchangeMechanism` of the conveyed exchange item | Library | the type of the flow that conveys the exchange item ([CE-04](#ce-04)), one of the mechanism definitions of the library: `flow : <mechanism> of <exchange item> from cp1.<feature> to cp2.<feature>;` (see [EI-02](16-ExchangeItem.md#ei-02)) | The communication mechanism used to convey the exchange item | P1, P2: see the Decisions of the [EI section](16-ExchangeItem.md#decisions) |

## Example

From [`examples/concepts/exchanges.sysml`](../../examples/concepts/exchanges.sysml), validated with the SysML v2 pilot implementation.

```
			// CE-01: a component exchange between two component ports (CE-02, CE-03)
			interface cable : ComponentExchange
				connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
				// CE-04: exchange items conveyed by the component exchange: one flow for each exchange item
				flow of 'Raw Optical Data X' from cp1.rawOpticalDataX to cp2.rawOpticalDataX;
				flow of 'Raw Optical Data Y' from cp1.rawOpticalDataY to cp2.rawOpticalDataY;
				// EA-01: the functional exchange allocated to the component exchange
				allocation : ExchangeAllocation allocate 'Root Function'.'Optical Data' to self;
			}
		}
		// CE-07: the same definition groups component exchanges
		metadata 'Cables' : ExchangeCategory about system::cable;
```

```
			part 'Optical Sensor Unit' : Component {
				// CP-01: a component port
				port 'Cable Connector' : ComponentPort {
					// CP-02: an output port; CP-03: one directed feature for each exchange item that goes through the port
					out item rawOpticalDataX : 'Raw Optical Data X' [0..*];
					out item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
				}
				part 'Image Sensor' : Component {
					perform 'Root Function'.'Capture Movement';
					port 'Sensor Output' : ComponentPort {
						out item rawOpticalDataX : 'Raw Optical Data X' [0..*];
						out item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
					}
					// CP-04: a function port of a performed function is allocated to the component port; the allocation is owned by the component
					allocation : FunctionPortAllocation allocate 'Capture Movement'.FOP1 to 'Sensor Output';
				}
				// CE-08: the port of the component is delegated to a port of its sub-component, exchange item by exchange item
				bind 'Cable Connector'.rawOpticalDataX = 'Image Sensor'.'Sensor Output'.rawOpticalDataX;
				bind 'Cable Connector'.rawOpticalDataY = 'Image Sensor'.'Sensor Output'.rawOpticalDataY;
			}
```

```
				part 'Status Monitor' : Component {
					port 'Status Output' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
				}
				// CE-08: a delegation between two ports that carry no exchange item yet
				bind 'Status Output' = 'Status Monitor'.'Status Output';
```
From [`examples/concepts/exchange-item.sysml`](../../examples/concepts/exchange-item.sysml), validated with the SysML v2 pilot implementation.

```
				// EI-02: the exchange mechanism, stated by a flow of the component exchange
				flow : EventMechanism of 'Status Report' from cp1.statusReport to cp2.statusReport;
```

## Decisions

- The exchange items conveyed by a component exchange are the flows that it owns, one for each exchange item ([CE-04](#ce-04)). Each flow has its own direction, from `cp1` to `cp2` or from `cp2` to `cp1`: a component exchange can convey exchange items in both directions. The component exchange stays one element, displayed as one link.
- The flows are independent of the functional exchanges allocated to the component exchange, as the list of conveyed exchange items is in Capella: the Capella reference has no constraint, and the consistency with the exchange items of the allocated functional exchanges is only checked by validation rules that raise warnings. It is not constrained in the library either.
- **Exchange mechanism.** Each flow of a component exchange states the exchange mechanism of the exchange item that it conveys with its type, one of the mechanism definitions of the library ([CE-09](#ce-09)). A flow with no type has no exchange mechanism. The reasons, and the settings of each mechanism, are in the Decisions of the [EI section](16-ExchangeItem.md#decisions).
- Not retained for [CE-04](#ce-04): a list declared in the library, with one typed subset for each exchange item, as for functional exchanges ([FE-06](11-FunctionalExchange.md#fe-06)): between two ports, SysML v2 has the native construct, and a convention is not needed.
- A communication mean of the Operational Analysis is written like any other component exchange, between two component ports ([CE-01](#ce-01)), and conveys its exchange items in the same way ([CE-04](#ce-04)): the ports exist in the model and tooling may hide them (see the Decisions of the [CP section](13-ComponentPort.md#decisions)).
- The list of allocated functional exchanges is not stored on the component exchange ([CE-05](#ce-05)): see the EA section.
- **Delegation.** A port of a component is delegated to a port of one of its sub-components with binding connectors, owned by the component ([CE-08](#ce-08)): one binding for each exchange item, between the feature of the port of the component and the feature of the port of the sub-component ([CP-03](13-ComponentPort.md#cp-03)). A binding states that the two features are the same exchange item, seen from outside and from inside the component: they have the same direction. A port can so be delegated to several ports of its sub-components, each of them taking some of its exchange items. It is recommended to connect a decomposed component through its own ports, not through the ports of its sub-components. A binding can be named (`binding <name> bind ... = ...;`).
- When the two ports carry no exchange item yet, the binding is written between the two ports. It states that they are the same interaction point: such a port cannot be delegated to several ports.
- A delegation is not a `ComponentExchange`: it conveys no exchange items of its own and no functional exchange is allocated to it. A Capella component exchange of kind Delegation is written as bindings; its description, status and property values are not translated.
- Not retained for [CE-08](#ce-08): a `kind` attribute on `ComponentExchange`, or a specialization of `ComponentExchange` for delegations (a connection between the two ports tells other tools that two different ports are linked, not that the port of the component is the port of its sub-component, and it adds to the library).
- **Assembly and Flow.** These kinds come from UML and SysML v1, where they go with standard ports and flow ports ([CP-05](13-ComponentPort.md#cp-05)). They are not reproduced: a component exchange that is not a delegation is a `ComponentExchange`.
- Node Components have physical links, not component exchanges (see [OP-PHYS](../ArcadiaLibraryMapping.md#op-phys)).

## Tooling requirements

- [CE-04](#ce-04): tooling can propose the exchange items of the allocated functional exchanges, and report the differences.
- [CE-05](#ce-05): the allocated functional exchanges of a component exchange are computed from the allocations.
- [CE-07](#ce-07): category links between components follow the rules given for functions ([FE-05](11-FunctionalExchange.md#fe-05)).
- [CE-08](#ce-08): the bindings between a port of a component and a port of one of its sub-components are displayed as one delegation link. Tooling replaces a binding between two ports by bindings between their features when exchange items are added to them. It reports a delegation between two features that do not have the same direction, a port that carries no exchange item and is delegated to several ports, and an exchange item of a port that is delegated to several ports.

## SysML v2 limitations

- A stored reference to flows (`ref flow`) on the interface is rejected by the pilot implementation (see the FC section).
- In a component exchange, the ends of a flow are written from `cp1` and `cp2`, the ends of the interface. A path that starts from the components is rejected by the pilot implementation ("Must be an accessible feature").

## Open points

[OP-CE-KIND](../ArcadiaLibraryMapping.md#op-ce-kind), [OP-CATEGORIES](../ArcadiaLibraryMapping.md#op-categories), [OP-PHYS](../ArcadiaLibraryMapping.md#op-phys), [OP-MECHANISM](../ArcadiaLibraryMapping.md#op-mechanism) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

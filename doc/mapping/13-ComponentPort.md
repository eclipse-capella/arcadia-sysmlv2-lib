# Component Port

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Component Exchange](12-ComponentExchange.md) | Next: [Exchange Allocation](14-ExchangeAllocation.md)

## Library definition

```
    port def ComponentPort :> ArcadiaElement {
		private doc /* A generic Arcadia Component Port, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
		 * The direction of the port is given by its directed features. A port has one directed feature for each Exchange Item
		 * that goes through it: 'out item <name> : <exchange item> [0..*];' or 'in item <name> : <exchange item> [0..*];'.
		 * A direction of the port that no Exchange Item covers yet has a generic feature: 'out [0..*] : ExchangeItem;'
		 * for an output port, 'in [0..*] : ExchangeItem;' for an input port, both for a bidirectional port. */
		ref item providedInterfaces: Interface [*];
		ref item requiredInterfaces: Interface [*];
    }

	allocation def FunctionPortAllocation :> ArcadiaElement {
		private doc /* A generic Arcadia allocation of a function port to a component port: what goes through the function port
		 * of a function performed by a component goes through this port of the component.
		 * It is owned by the component that owns the component port, as a port cannot own an allocation, and is written
		 * 'allocation : FunctionPortAllocation allocate <performed function>.<function port> to <component port>;'.
		 * The function ports allocated to a component port are derived by tooling from these allocations. */
		end functionPort : ExchangeItem;
		end componentPort : ComponentPort;
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="cp-01"></a>CP-01 | Component Port | `fa::ComponentPort` | Library | `port def ComponentPort :> ArcadiaElement`, used as `port x : ComponentPort` | A place of interaction between a component and the other components or actors of its environment. Called "behavioral port" in Arcadia | P1: a component port is a port |
| <a id="cp-02"></a>CP-02 | Orientation (In, Out, InOut) | `fa::ComponentPort.orientation` | Native | the direction of the features of the port ([CP-03](#cp-03)). Each direction of the port that no exchange item covers yet has a generic feature: `out [0..*] : ExchangeItem;` for an output port, `in [0..*] : ExchangeItem;` for an input port, both for a bidirectional port. A bidirectional port that carries exchange items in one direction only keeps the generic feature of the other: `out item <name> : <exchange item> [0..*]; in [0..*] : ExchangeItem;` | Direction of the port | P1, P2: a SysML v2 port has no direction, its features have one, and any tool can read them. P3: no attribute is added to the library |
| <a id="cp-03"></a>CP-03 | Exchange items that go through the port | no dedicated feature on the port: the exchange items come from its component exchanges and its allocated function ports | Native | one directed feature of the port for each exchange item: `out item <name> : <exchange item> [0..*];`. The feature is named after the exchange item, in lowerCamelCase (`rawOpticalDataX`), with the suffix `In` or `Out` when the same exchange item goes both ways | What the port receives or sends | P1: the standard way to say what goes through a port |
| <a id="cp-04"></a>CP-04 | Allocated function ports | `information::PortAllocation`, owned by the component port (`information::Port.ownedPortAllocations`; derived: `fa::ComponentPort.allocatedFunctionPorts`) | Library | `allocation def FunctionPortAllocation :> ArcadiaElement`, used as `allocation : FunctionPortAllocation allocate <performed function>.<function port> to <component port>;` in the component that owns the port, one for each allocated function port. The list of the function ports allocated to a port is derived | A function port of a function performed by the component is allocated to a port of the component: what goes through the function port goes through the component port | P1: native allocation, as for the allocation of a functional exchange to a component exchange ([EA-01](14-ExchangeAllocation.md#ea-01)). P3: a thin typing that lets tools recognize the allocation, and that carries its description and status |
| <a id="cp-05"></a>CP-05 | Kind (Standard, Flow) | `fa::ComponentPort.kind` | Not translated – legacy | none | Standard ports provide and require interfaces; flow ports carry flows | The distinction comes from SysML v1. Any component port can have directed features and provided or required interfaces |
| <a id="cp-06"></a>CP-06 | Provided and required interfaces | `information::Port.providedInterfaces`, `requiredInterfaces` | Library | `ref item providedInterfaces: Interface [*]` and `ref item requiredInterfaces: Interface [*]`, set with `ref item :>> providedInterfaces = (...)` | The interfaces that the port provides or requires (see the [IF section](22-Interface.md)) | P3: needed by Arcadia (see the decisions of the IF section) |

## Example

From [`examples/concepts/exchanges.sysml`](../../examples/concepts/exchanges.sysml), validated with the SysML v2 pilot implementation.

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
					allocation : FunctionPortAllocation allocate 'Capture Movement'.'FOP 1' to 'Sensor Output';
				}
				// CE-08: the port of the component is delegated to a port of its sub-component, exchange item by exchange item
				bind 'Cable Connector'.rawOpticalDataX = 'Image Sensor'.'Sensor Output'.rawOpticalDataX;
				bind 'Cable Connector'.rawOpticalDataY = 'Image Sensor'.'Sensor Output'.rawOpticalDataY;
			}
```

```
				// CP-02: an input port
				port 'Cable Connector' : ComponentPort {
					in item rawOpticalDataX : 'Raw Optical Data X' [0..*];
					in item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
				}
				allocation : FunctionPortAllocation allocate 'Transform Raw Optical Data'.'FIP 2' to 'Cable Connector';
				// CP-02: an output port that carries no exchange item yet
				port 'Status Output' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
				// CP-02: a bidirectional port
				port 'Debug Link' : ComponentPort {
					in [0..*] : ExchangeItem;
					out [0..*] : ExchangeItem;
				}
```

## Decisions

- **Direction.** A component port has no direction attribute: its direction is read on its directed features ([CP-02](#cp-02)). An output port has `out` features, an input port `in` features, a bidirectional port both. A port whose orientation is not set has none.
- A port has one directed feature for each exchange item that goes through it ([CP-03](#cp-03)), with the same writing for one or for several exchange items. The multiplicity `[0..*]` states that the exchange item may go through the port, not that it always does. The feature has a name, so that the flows of the component exchanges ([CE-04](12-ComponentExchange.md#ce-04)) and the delegations ([CE-08](12-ComponentExchange.md#ce-08)) can designate it. Capella has no such list on the port: tooling fills it from the component exchanges and the allocated function ports of the port. The interfaces of the port only give its `providedInterfaces` and `requiredInterfaces` lists: a provider or requirer role says nothing of the direction of each exchange item.
- A port can be oriented before any exchange item goes through it: it then has a directed feature typed by `ExchangeItem` (`out [0..*] : ExchangeItem;`), which is replaced by the features of its exchange items when they are added in that direction. On a bidirectional port, each exchange item is a feature of its direction, and a direction that no exchange item covers keeps its generic feature: the declared direction of the port and the directions of the exchanges modeled so far are two different pieces of information.
- Not retained for [CP-02](#cp-02): a direction attribute in the library (it repeats what the directed features already say, nothing keeps the two consistent, other tools do not read it, and it cannot represent a Capella port whose orientation is not set).
- Orientation of a Capella port: OUT gives `out` features, IN `in` features, INOUT both, UNSET none.
- **Allocation of a function port** ([CP-04](#cp-04)). It is an allocation typed by `FunctionPortAllocation`, written as the allocation of a functional exchange to a component exchange ([EA-01](14-ExchangeAllocation.md#ea-01)). Its two ends are feature chains to the function port and to the component port: any tool can navigate from one to the other in the model. As a connection, the allocation relates occurrences; it neither imposes a transfer nor binds the values of the two ports. A port usage cannot own an allocation (see limitations): the allocation is owned by the component that owns the port, and the port is its target. The function port is reached through the function that the component performs (`'Capture Movement'.'FOP 1'`), not through the function of the functional breakdown: the allocation holds for this component. It cannot be derived from the allocations of functional exchanges to component exchanges, because a port can be allocated before any exchange exists.
- Not retained for [CP-04](#cp-04): a reference of the port to its function ports, `ref item allocatedFunctionPorts: ExchangeItem [*]` set with `= (<function port>, ...)` (an earlier choice: a function port is a parameter, so the expression designates the exchange items that go through it, not the port; it binds values, as a `bind` between the parameter and an item of the port would); and a dependency between the two ports (it relates the model elements, but it only says that they are related, where Arcadia speaks of an allocation).
- The provided and required interfaces of a port ([CP-06](#cp-06)) are described in the [IF section](22-Interface.md), with an example.
- A component port of a hosted component is made accessible through a physical port of its hosting component: see [PHYS-02](23-PhysicalLinksAndPaths.md#phys-02).
- In the Operational Analysis, a Capella communication mean links two entities directly, without ports. In SysML v2 an interface links two ports: the two component ports exist in the model, as in the other engineering perspectives, and tooling may hide them in the Operational Analysis. This is the choice already made for the interactions between activities (see the Decisions of the [FE section](11-FunctionalExchange.md#decisions)).
- Node Components have physical ports, not component ports (see the [PHYS section](23-PhysicalLinksAndPaths.md)).

## Tooling requirements

- [CP-02](#cp-02): the direction of a port is computed from its directed features and changes its icon. Tooling creates, changes or removes the directed features when the user sets the direction of the port.
- [CP-04](#cp-04): the allocation is displayed as a link between the function port and the component port. Tooling computes the function ports allocated to a component port, creates the allocation in the component that owns the port, and removes it with the port or with the function port. It checks what the language does not: that the ends are a function port (a parameter of a function) and a port of the component, not only features of the right types; that the function is performed by the component that owns the port; and, when they are given, that the directions and the exchange items of the two ports agree. It checks what the language does not: that the ends are a function port (a parameter of a function) and a port of the component, not only features of the right types; that the function is performed by the component that owns the port; and, when they are given, that the directions and the exchange items of the two ports agree. It checks what the language does not: that the ends are a function port (a parameter of a function) and a port of the component, not only features of the right types; that the function is performed by the component that owns the port; and, when they are given, that the directions and the exchange items of the two ports agree. It checks what the language does not: that the ends are a function port (a parameter of a function) and a port of the component, not only features of the right types; that the function is performed by the component that owns the port; and, when they are given, that the directions and the exchange items of the two ports agree.

## SysML v2 limitations

- A port has no direction: only its features have one.
- A port usage cannot own an allocation: the pilot implementation answers "Nested usages in a port usage (other than ports) must be referential".

## Open points

None.

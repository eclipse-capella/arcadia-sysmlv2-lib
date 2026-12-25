# Exchange Item

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Realization](15-Realization.md) | Next: [Requirements](17-Requirements.md)

## Library definition

```
	item def ExchangeItem :> ArcadiaElement{
		private doc /* A generic Arcadia ExchangeItem, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
		 * An Exchange Item of a model is an item definition that specializes ExchangeItem:
		 * 'item def <name> :> ExchangeItem;'. */
	}

	abstract flow def ExchangeMechanism :> Flows::Flow {
		private doc /* The exchange mechanism of an exchange: the way it conveys its Exchange Item.
		 * A Functional Exchange, or a flow owned by a Component Exchange, states its exchange mechanism with a second type,
		 * one of the four definitions below:
		 * 'flow <name> : FunctionalExchange, EventMechanism from <port> to <port> { ref item :>> payload : <exchange item> [*]; }'.
		 * An exchange that is typed by none of them has no exchange mechanism.
		 * The settings of a mechanism are not a complete specification of the communication protocol. */
	}

	flow def FlowMechanism :> ExchangeMechanism {
		private doc /* The Flow exchange mechanism: in the method, a continuous supply of the Exchange Item.
		 * The transfer is not instantaneous: it may take time. */
		attribute :>> isInstant = false;
	}

	flow def EventMechanism :> ExchangeMechanism {
		private doc /* The Event exchange mechanism: in the method, asynchronous information that is taken into account rapidly.
		 * The transfer is instantaneous; this says nothing of the time the target takes to process the Exchange Item. */
		attribute :>> isInstant = true;
	}

	flow def OperationMechanism :> ExchangeMechanism {
		private doc /* The Operation exchange mechanism: a sporadic supply of data, with returned data.
		 * The elements of the Exchange Item are parameters, with a direction. The exchange goes from the caller to the
		 * component or function that executes the operation; the returned data is not carried by this transfer.
		 * The transfer is not instantaneous: it may take time. */
		attribute :>> isInstant = false;
	}

	flow def SharedDataMechanism :> ExchangeMechanism {
		private doc /* The Shared Data exchange mechanism: data that is read or written without regard to its producers
		 * and consumers, in the method. The transfer does not remove the Exchange Item from the source, and it may start
		 * after the Exchange Item is available at the source. These settings specify neither an independent copy nor a
		 * complete read and write protocol. The transfer is not instantaneous. */
		attribute :>> isInstant = false;
		attribute :>> isMove = false;
		attribute :>> isPush = false;
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="ei-01"></a>EI-01 | Exchange Item | `information::ExchangeItem` | Library | `item def ExchangeItem :> ArcadiaElement`, specialized by each exchange item of a model: `item def <name> :> ExchangeItem;` | An ordered set of references to elements routed together during an exchange between functions, components and actors | P1: an exchange item is a type of things that are exchanged: it is an item definition, and what goes through ports and exchanges is typed by it |
| <a id="ei-02"></a>EI-02 | Exchange mechanism (Flow, Operation, Event, Shared Data) | `information::ExchangeItem.exchangeMechanism` | Library | a second type of each exchange that carries the exchange item: `FlowMechanism`, `EventMechanism`, `OperationMechanism` or `SharedDataMechanism`. On a functional exchange: `flow x : FunctionalExchange, <mechanism> from <output port> to <input port> { ref item :>> payload : <exchange item> [*]; }`. On a flow of a component exchange: `flow : <mechanism> of <exchange item> from cp1.<feature> to cp2.<feature>;`. An exchange with no mechanism (Unset in Capella) is typed by none of them | The communication mechanism used to convey the exchange item. As described by Capella: Flow, a continuous supply of data; Operation, a sporadic supply of data with returned data; Event, asynchronous information that is taken into account rapidly; Shared Data, data that is read or written without regard to its producers and consumers | P1, P2: in SysML v2 the way something is transferred is a property of the flow, not of what is transferred (see Decisions) |
| <a id="ei-03"></a>EI-03 | Exchange item elements | `information::ExchangeItem.ownedElements` (`information::ExchangeItemElement`, with its name, its type and its minimum and maximum cardinalities) | Native | one feature of the item definition for each element, with its type and its multiplicity. Its keyword follows its type ([DATA-01](24-DataModel.md#data-01) to [DATA-05](24-DataModel.md#data-05)): `attribute <name> : <type> [<multiplicity>];` for a data type or a primitive class, `item <name> : <type> [<multiplicity>];` for a class. Its order and its uniqueness are written as for a property ([DATA-09](24-DataModel.md#data-09), [DATA-10](24-DataModel.md#data-10)) | The data carried by the exchange item, with reference to the data model: each element has a name, a type and a multiplicity | P1: the content of an item definition is given by its features |
| <a id="ei-04"></a>EI-04 | Abstract, final | `capellacore::GeneralizableElement.abstract`, `modellingcore::FinalizableElement.final` | Not translated – rarely used | none | Inheritance settings of the exchange item | P4 |
| <a id="ei-05"></a>EI-05 | Realization of an exchange item | `information::InformationRealization`, owned by the realizing exchange item | Library | `allocation def :> Realization { end realized : <realized exchange item>; end realizing : <realizing exchange item>; }`, without name, written in the realizing exchange item | An exchange item realizes an exchange item of the previous engineering perspective | P1: a standard allocation definition, which specializes the library `Realization` ([REAL-01](15-Realization.md#real-01)) so that the realization keeps its status and its property values. `allocate` links usages, not definitions (see Decisions) |
| <a id="ei-06"></a>EI-06 | Composite element | `information::ExchangeItemElement.composite` | Native | a composite element is a plain feature ([EI-03](#ei-03)); an element that is not composite is a reference: `ref item <name> : <type>;` | Whether the exchange item contains the element or only refers to it | P1 |
| <a id="ei-07"></a>EI-07 | Direction of an element (In, Out, Inout) | `information::ExchangeItemElement.direction` | Native | the direction of the feature: `in item <name> : <type>;`, `out item <name> : <type>;` or `inout item <name> : <type>;`. An element whose direction is Unset has no direction keyword | When the exchange goes both ways, the direction in which the element is conveyed: `in` in the direction of the exchange, `out` in the reverse direction | P1: a feature has a direction. The Return and Exception values of Capella are not reproduced (see Decisions) |
| <a id="ei-08"></a>EI-08 | Kind of an element (Type, Member) | `information::ExchangeItemElement.kind` | Not translated – replaced by the exchange mechanism ([EI-02](#ei-02)) | none | Whether the element is a parameter of the exchange item (Member) or not (Type) | Capella sets this value from the exchange mechanism: Member when the mechanism is Operation, Type otherwise. Its documentation gives a meaning to Type for the other mechanisms: a single element, whose type defines the whole structure of the exchange item. In both cases the element is a feature of the definition ([EI-03](#ei-03)): there is nothing more to keep |
| <a id="ei-09"></a>EI-09 | Referenced properties of an element | `information::ExchangeItemElement.referencedProperties` | Not translated – rarely used | none | A selection of properties of the class that types the element | P4: the element is typed by the whole class. A model that needs a part of a class defines a class for it. Found in the Capella sample model of an in-flight entertainment system: rare use is a presumption, and the real use of this setting is to be confirmed ([OP-DATA-USAGE](../ArcadiaLibraryMapping.md#op-data-usage)) |

## Example

From [`examples/concepts/exchange-item.sysml`](../../examples/concepts/exchange-item.sysml), validated with the SysML v2 pilot implementation.

```
	package Data {
		// types of the elements of the exchange items below
		item def Position;
		item def Seat;
		item def Request;
	}

	package Interfaces {
		private import Data::*;
		// EI-01: an exchange item
		item def 'Raw Optical Data' :> ExchangeItem;

		item def 'Status Report' :> ExchangeItem {
			// EI-03: the elements of an exchange item, with their type and their multiplicity
			item position : Position;
			item previousPositions : Position [0..*];
			// EI-06: an element that the exchange item does not contain
			ref item seat : Seat;
		}

		item def 'Position Request' :> ExchangeItem {
			// EI-07: the direction of an element
			in item request : Request;
			out item answer : Position;
		}

		// EI-05: an exchange item realizes the exchange items of the previous engineering perspective:
		// an allocation definition without name, written in the realizing exchange item
		item def 'Optical Sample' :> ExchangeItem {
			allocation def :> Realization {
				end realized : 'Raw Optical Data';
				end realizing : 'Optical Sample';
			}
			// an exchange item can realize several exchange items
			allocation def :> Realization {
				end realized : 'Status Report';
				end realizing : 'Optical Sample';
			}
		}
```

```
			// EI-02: the exchange mechanism, stated by the functional exchange
			flow 'Position Report' : FunctionalExchange, EventMechanism
				from 'Track Position'.'FOP 1' to 'Display Position'.'FIP 3' {
				ref item :>> payload : 'Status Report' [*];
			}
			flow 'Position Query' : FunctionalExchange, OperationMechanism
				from 'Display Position'.'FOP 4' to 'Track Position'.'FIP 2' {
				ref item :>> payload : 'Position Request' [*];
			}
```

```
				// EI-02: the exchange mechanism, stated by a flow of the component exchange
				flow : EventMechanism of 'Status Report' from cp1.statusReport to cp2.statusReport;
```

## Decisions

- **An exchange item is a definition.** In Arcadia an exchange item is a type, like a data class: it is declared once and it types what goes through ports and exchanges. It is an item definition that specializes `ExchangeItem`, so that tooling recognizes it as an Arcadia exchange item. This is also what the triggers of state transitions and the messages of scenarios need: they accept or send something of a given type.
- **Exchange items are defined in the `Interfaces` package or in the `Data` package** of an engineering perspective, or in one of their sub-packages ([STRUCT-06](03-DefaultModelStructure.md#struct-06), [STRUCT-07](03-DefaultModelStructure.md#struct-07), [PKG-03](04-Packages.md#pkg-03), [PKG-04](04-Packages.md#pkg-04)). Capella allows both and the Arcadia method sets no rule. For a new model, the `Interfaces` package is recommended: an exchange item says what goes through ports and exchanges, and Capella puts it in an interface package when it is created from an interface; the `Data` package is then left to the classes and the types. An exchange item that Capella holds in an Interface Pkg is in `Interfaces`, one that it holds in a Data Pkg is in `Data`. The recommended place is to be confirmed: see [OP-EI-PLACEMENT](../ArcadiaLibraryMapping.md#op-ei-placement).
- Exchange items type function ports ([FPORT-03](09-FunctionPort.md#fport-03), [FPORT-04](09-FunctionPort.md#fport-04)), the payload of functional exchanges ([FE-02](11-FunctionalExchange.md#fe-02), [FE-06](11-FunctionalExchange.md#fe-06)), the features of component ports ([CP-03](13-ComponentPort.md#cp-03)) and the flows of component exchanges ([CE-04](12-ComponentExchange.md#ce-04)).
- Not retained for [EI-01](#ei-01): an exchange item as an item usage (`item <name> : ExchangeItem;`) listed by value by the ports and the exchanges that carry it (`= (item1, item2)`). It kept one list for one or several exchange items, but it is not how SysML v2 says what flows: a flow and a parameter are typed, they do not list values, and a transition cannot be triggered by a usage.
- **The elements of an exchange item are the features of its definition** ([EI-03](#ei-03)), in the order of the exchange item. The keyword of the feature follows the type of the element: `attribute` for a data type or a primitive class, `item` or `ref item` for a class (see the [Data model](24-DataModel.md#decisions) section).
- An element that the exchange item does not contain is a reference ([EI-06](#ei-06)), and the direction of an element is the direction of its feature ([EI-07](#ei-07)): both are standard SysML v2. In Capella a direction can only be set when the exchange mechanism is Operation; here it is a check left to tooling. The Return and Exception directions of Capella are not reproduced.
- **The exchange mechanism is stated by the exchange, not by the exchange item** ([EI-02](#ei-02)). In Arcadia, and in Capella, the exchange mechanism belongs to the exchange item. In SysML v2 an item definition says what is transferred, and the flow says how. A functional exchange, or a flow of a component exchange, is therefore also typed by one of the four mechanism definitions of the library. Each exchange states the mechanism that Capella holds on the exchange item that it carries. This is a change from the method, to be confirmed: see [OP-MECHANISM](../ArcadiaLibraryMapping.md#op-mechanism) and [ME-MECHANISM](../ArcadiaLibraryMapping.md#me-mechanism).
- A mechanism definition marks the exchange, and sets the native features of the SysML v2 transfer, which any tool, a simulation tool in particular, reads: `isInstant` (the transfer is instantaneous; it has no default value), `isMove` (the exchange item leaves the source; default `true`) and `isPush` (the transfer starts as soon as the exchange item is available at the source; default `true`). Without a setting, the default values would apply to every mechanism. These settings are the native part of a mechanism, not its whole description: they do not state that a flow is continuous, how an operation is called and answered, or how a shared data is read and written.
  - `FlowMechanism`: `isInstant = false`: the transfer may take time (in the method, a continuous supply).
  - `EventMechanism`: `isInstant = true`: the transfer is instantaneous, which says nothing of the time the target takes to process the exchange item (in the method, information taken into account rapidly).
  - `OperationMechanism`: `isInstant = false`. The exchange goes from the caller to the function or component that executes the operation, as in the scenarios of Capella; the caller starts it (`isPush` keeps its default value). The returned data is not carried by the exchange: in the method, a request and its response are two functional exchanges.
  - `SharedDataMechanism`: `isInstant = false`, `isMove = false` (the transfer does not remove the exchange item from the source), `isPush = false` (the transfer may start after the exchange item is available at the source, as the reading of a shared data is started by the reader). These settings specify neither an independent copy for the target nor a complete read and write protocol.
- Not retained: no setting for Event, as Capella describes an event as taken into account rapidly rather than instantly, and the SysML v2 examples use `isInstant` only for flows inside a part; no `isPush = false` for Shared Data, as Capella also allows an exchange of shared data by publish and subscribe.
- Not retained for [EI-02](#ei-02): an attribute of the exchange item, with an enumeration of the library (it follows the method, but no other tool reads it, and it says nothing in SysML v2 about the transfer); the native settings written on each exchange, without definitions (the Operation mechanism cannot be written, and tooling cannot recognize the mechanism of an exchange); a message, sent and accepted, for the Event mechanism (the exchange would no longer link two function ports, unlike all the other exchanges).
- A functional exchange with several exchange items ([FE-06](11-FunctionalExchange.md#fe-06)) has one exchange mechanism at most: it is written when all the mechanisms that are set agree (Unset is ignored); when they differ, the exchange is typed by none of them.
- [EI-08](#ei-08): the kind of an element is not reproduced. Capella sets it from the exchange mechanism, and its standard property sheet does not let the user change it. Whatever its kind, an element is written as a feature of the definition: there is nothing more to keep.
- **The realization of an exchange item is an allocation definition** ([EI-05](#ei-05)). `allocate` links usages, and an exchange item is a definition, so the realization is written as an allocation definition that specializes `Realization` ([REAL-01](15-Realization.md#real-01)) and gives its two ends the two exchange items. It has no name, as the Capella realization has none, and it is written in the realizing exchange item, the owner of every Arcadia allocation ([REAL](15-Realization.md#decisions)). An exchange item that realizes two exchange items has two allocation definitions. As `Realization` is an Arcadia element, the realization keeps its status and its property values. This works because an exchange item specializes `ArcadiaElement`; it is not the case of the other data definitions ([DATA-28](24-DataModel.md#data-28)). Not retained: a named allocation definition for each pair of exchange items (a name that Capella does not have, and nothing links it to `Realization`).

## Tooling requirements

- An exchange item is shown in data diagrams, and in the properties of the elements that reference it.
- Tooling lets the user create an exchange item in the `Interfaces` package, in the `Data` package and in their sub-packages. Wherever an exchange item is chosen (function port, functional exchange, component port, component exchange), tooling offers the exchange items of both packages.
- [EI-02](#ei-02): tooling shows the exchange mechanism of an exchange and lets the user choose it: none, or one of the four mechanism definitions.
- [EI-02](#ei-02): tooling reports the exchanges that carry the same exchange item with different exchange mechanisms: in Arcadia the mechanism is the same wherever the exchange item is carried.
- [EI-07](#ei-07): tooling reports an exchange item that has directed elements and is carried by an exchange whose mechanism is not Operation.

## SysML v2 limitations

- No official SysML v2 example shows an allocation between two definitions ([EI-05](#ei-05)). The pilot implementation accepts an allocation definition that specializes `Realization` and whose ends are exchange items, written in an item definition. It refuses a redefinition of the ends with `:>>` ("Redefining feature must be an end feature"). This writing is validated by the pilot implementation only. It is a convention of this mapping: an allocation definition describes the allocations between the items of the two definitions, and tooling reads it as the realization link between the two exchange items.
- No official SysML v2 example shows a flow whose payload has directed features ([EI-07](#ei-07)): this writing is validated by the pilot implementation only.
- The Operation exchange mechanism has no equivalent setting on a SysML v2 flow. No official SysML v2 example uses the `isMove` and `isPush` settings, which `SharedDataMechanism` carries.

## Open points

[OP-DATA-USAGE](../ArcadiaLibraryMapping.md#op-data-usage), [OP-MECHANISM](../ArcadiaLibraryMapping.md#op-mechanism), [OP-EI-PLACEMENT](../ArcadiaLibraryMapping.md#op-ei-placement) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

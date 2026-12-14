# Exchange Item

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Realization](15-Realization.md) | Next: [Requirements](17-Requirements.md)

## Library definition

```
	item def ExchangeItem :> ArcadiaElement{
		private doc /* A generic Arcadia ExchangeItem, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
		 * An Exchange Item of a model is an item definition that specializes ExchangeItem:
		 * 'item def <name> :> ExchangeItem;'. */
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="ei-01"></a>EI-01 | Exchange Item | `information::ExchangeItem` | Library | `item def ExchangeItem :> ArcadiaElement`, specialized by each exchange item of a model: `item def <name> :> ExchangeItem;` | An ordered set of references to elements routed together during an exchange between functions, components and actors | P1: an exchange item is a type of things that are exchanged: it is an item definition, and what goes through ports and exchanges is typed by it |
| <a id="ei-02"></a>EI-02 | Exchange mechanism (Flow, Operation, Event, Shared Data) | `information::ExchangeItem.exchangeMechanism` | Deferred – [OP-DATA](../ArcadiaLibraryMapping.md#op-data) | none | The communication mechanism of the exchange item | Not decided yet |
| <a id="ei-03"></a>EI-03 | Exchange item elements | `information::ExchangeItem.ownedElements` (`information::ExchangeItemElement`) | Deferred – [OP-DATA](../ArcadiaLibraryMapping.md#op-data) | none | The data carried by the exchange item, with reference to the data model | Not decided yet |
| <a id="ei-04"></a>EI-04 | Abstract, final | `capellacore::GeneralizableElement.abstract`, `modellingcore::FinalizableElement.final` | Not translated – rarely used | none | Inheritance settings of the exchange item | P4 |
| <a id="ei-05"></a>EI-05 | Realization of an exchange item | `information::InformationRealization`, owned by the realizing exchange item | Deferred – [OP-DATA](../ArcadiaLibraryMapping.md#op-data) | none | An exchange item realizes an exchange item of the previous engineering perspective | Not decided yet: to be treated with the realization of the other data elements (see Decisions) |

## Example

From [`examples/concepts/exchange-item.sysml`](../../examples/concepts/exchange-item.sysml), validated with the SysML v2 pilot implementation.

```
	package Data {
		// EI-01: an exchange item
		item def 'Raw Optical Data' :> ExchangeItem;
	}
```

## Decisions

- **An exchange item is a definition.** In Arcadia an exchange item is a type, like a data class: it is declared once and it types what goes through ports and exchanges. It is an item definition that specializes `ExchangeItem`, so that tooling recognizes it as an Arcadia exchange item. This is also what the triggers of state transitions and the messages of scenarios need: they accept or send something of a given type.
- Exchange items are defined in the `Data` package of each engineering perspective. They type function ports ([FPORT-03](09-FunctionPort.md#fport-03), [FPORT-04](09-FunctionPort.md#fport-04)), the payload of functional exchanges ([FE-02](11-FunctionalExchange.md#fe-02), [FE-06](11-FunctionalExchange.md#fe-06)), the features of component ports ([CP-03](13-ComponentPort.md#cp-03)) and the flows of component exchanges ([CE-04](12-ComponentExchange.md#ce-04)).
- Not retained for [EI-01](#ei-01): an exchange item as an item usage (`item <name> : ExchangeItem;`) listed by value by the ports and the exchanges that carry it (`= (item1, item2)`). It kept one list for one or several exchange items, but it is not how SysML v2 says what flows: a flow and a parameter are typed, they do not list values, and a transition cannot be triggered by a usage.
- [EI-05](#ei-05): a `Realization` links two usages; it cannot link two definitions. The realization of exchange items is deferred, to be decided together with the realization of classes and of the other data elements ([OP-DATA](../ArcadiaLibraryMapping.md#op-data)). Until then, a migration does not keep the realizations between exchange items.

## Tooling requirements

- An exchange item is shown in data diagrams, and in the properties of the elements that reference it.

## SysML v2 limitations

None.

## Open points

[OP-DATA](../ArcadiaLibraryMapping.md#op-data) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

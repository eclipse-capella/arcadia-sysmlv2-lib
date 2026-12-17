# Functional Exchange

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Functional Chain](10-FunctionalChain.md) | Next: [Component Exchange](12-ComponentExchange.md)

## Library definition

```
	flow def FunctionalExchange :> ArcadiaElement{
	    private doc /* A generic Arcadia Functional Exchange, used across all Arcadia engineering perspectives. */
		ref item :>> payload : ExchangeItem [*];
		end source : Function;
		end target : Function;
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="fe-01"></a>FE-01 | Functional Exchange (Interaction in Operational Analysis) | `fa::FunctionalExchange` | Library | `flow def FunctionalExchange :> ArcadiaElement`, used as `flow x : FunctionalExchange from <output port> to <input port>;` | A possible interaction between a source function and a destination function, that transmits exchange items through their output and input ports | P1: a functional exchange is a flow |
| <a id="fe-02"></a>FE-02 | Exchanged item | `fa::FunctionalExchange.exchangedItems` | Library | the payload of the flow, declared with `of`: `flow x : FunctionalExchange of <exchange item> from <output port> to <input port>;` | The exchange item carried by the exchange | P1: the standard `payload` of a flow; it is redefined in the library so that it is typed by `ExchangeItem` |
| <a id="fe-03"></a>FE-03 | Source | derived `fa::FunctionalExchange.sourceFunctionOutputPort` | Library | `end source : Function`; the usage starts from an `out` parameter ([FPORT-02](09-FunctionPort.md#fport-02)) | The function, and its output port, from which the exchange starts | P1 |
| <a id="fe-04"></a>FE-04 | Target | derived `fa::FunctionalExchange.targetFunctionInputPort` | Library | `end target : Function`; the usage ends on an `in` parameter ([FPORT-01](09-FunctionPort.md#fport-01)) | The function, and its input port, where the exchange ends | P1 |
| <a id="fe-05"></a>FE-05 | Exchange categories | `fa::ExchangeCategory` (derived: `fa::FunctionalExchange.categories`) | Deferred – [OP-CATEGORIES](../ArcadiaLibraryMapping.md#op-categories) | none | A named group of functional exchanges, used to simplify diagrams | Not decided yet |
| <a id="fe-06"></a>FE-06 | Several exchanged items (migrated models only) | same as [FE-02](#fe-02) | Library | one typed subset of the payload for each exchange item, in the body of the flow: `ref item :> payload : <exchange item> [0..*];` | The exchange items that an exchange migrated from Capella may carry, not necessarily together | P5: a flow declares a single payload type; the exchange of Capella is kept as one flow. Not used in new models (see Decisions and [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items)) |
| <a id="fe-07"></a>FE-07 | Exchange mechanism | `information::ExchangeItem.exchangeMechanism` of the exchanged item | Library | a second type of the flow, one of the mechanism definitions of the library: `flow x : FunctionalExchange, <mechanism> from <output port> to <input port> { ref item :>> payload : <exchange item> [*]; }` (see [EI-02](16-ExchangeItem.md#ei-02)) | The communication mechanism used to convey the exchange item | P1, P2: see the Decisions of the [EI section](16-ExchangeItem.md#decisions) |

The allocation of a functional exchange to a component exchange is described in the EA section, its involvement in a functional chain in [FC-03](10-FunctionalChain.md#fc-03), and realizations in the REAL section.

## Example

From [`examples/concepts/exchanges.sysml`](../../examples/concepts/exchanges.sysml), validated with the SysML v2 pilot implementation.

```
			// FE-01: a functional exchange between two function ports (FE-03, FE-04)
			// FE-02: the exchange item it carries
			flow 'Motion Data' : FunctionalExchange of 'Motion Vector'
				from 'Transform Raw Optical Data'.FOP3 to 'Update Pointer Position'.FIP4;
			// FE-06: a functional exchange that carries several exchange items
			flow 'Optical Data' : FunctionalExchange
				from 'Capture Movement'.FOP1 to 'Transform Raw Optical Data'.FIP2 {
				ref item :> payload : 'Raw Optical Data X' [0..*];
				ref item :> payload : 'Raw Optical Data Y' [0..*];
			}
```
From [`examples/concepts/exchange-item.sysml`](../../examples/concepts/exchange-item.sysml), validated with the SysML v2 pilot implementation.

```
			// EI-02: the exchange mechanism, stated by the functional exchange
			flow 'Position Report' : FunctionalExchange, EventMechanism
				from 'Track Position'.FOP1 to 'Display Position'.FIP3 {
				ref item :>> payload : 'Status Report' [*];
			}
			flow 'Position Query' : FunctionalExchange, OperationMechanism
				from 'Display Position'.FOP4 to 'Track Position'.FIP2 {
				ref item :>> payload : 'Position Request' [*];
			}
```

## Decisions

- The flow usage connects the `out` and `in` parameters of the functions, which correspond to the function ports of Capella. The flow definition connects the functions, as in standard SysML v2.
- **Rule: one exchange item for each functional exchange.** The Arcadia method recommends a single exchange item on each functional exchange: a function port can carry several exchange items, and each exchange connected to it states the one that it conveys. This mapping makes it the rule for the models built with the library.
- **One exchange item.** The exchange item carried by the exchange is the payload of the flow, declared with `of` ([FE-02](#fe-02)): this is standard SysML v2, read by any tool. An exchange that carries no exchange item yet has no `of`.
- **Several exchange items: migrated models only.** Capella allows a functional exchange to list several exchange items, which it may carry, not necessarily together. A SysML v2 flow declares a single payload type. A migration keeps such an exchange as one flow, and each exchange item is a typed subset of its payload ([FE-06](#fe-06)). Whether this writing can be removed, a migration then splitting such an exchange, is an open point (see [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items)). The subsets declare the exchange items that are expected; they do not forbid the others. This writing is a convention of this mapping: a tool that does not know it reads a payload typed by `ExchangeItem`.
- Not retained for [FE-06](#fe-06): one flow for each exchange item (standard, but one exchange of Capella becomes several exchanges, with their functional chain involvements, categories and allocations; recorded as a candidate for an evolution of the method, see [ME-ITEMS](../ArcadiaLibraryMapping.md#me-items)); flows nested in the flow, between features nested in the parameters (see [FPORT-04](09-FunctionPort.md#fport-04)); and an item definition that groups the exchange items (it states that they go together).
- **Exchange mechanism.** A functional exchange states the exchange mechanism of the exchange item that it carries with a second type, one of the mechanism definitions of the library ([FE-07](#fe-07)): `FlowMechanism`, `EventMechanism`, `OperationMechanism` or `SharedDataMechanism`. An exchange with no second type has no exchange mechanism. The reasons, and the settings of each mechanism, are in the Decisions of the [EI section](16-ExchangeItem.md#decisions).
- In the library, `payload` is redefined (`:>>`), not subset: with a plain subsetting it would stay typed by `Anything`.
- In the Operational Analysis, an Arcadia interaction links two activities directly, without ports. In SysML v2 a flow links an output to an input: the two parameters exist in the model, and tooling may hide them in the Operational Analysis.

## Tooling requirements

- An exchange is displayed as an edge between two function ports; its exchange item and its exchange mechanism ([FE-07](#fe-07)) are shown in its properties.
- Tooling allows one exchange item at most on a functional exchange. It reports the functional exchanges that carry several exchange items ([FE-06](#fe-06)): they only come from a migration.

## SysML v2 limitations

- A flow has a single payload declaration (`of`), with a single type. There is no native way to state that a flow carries either of several item definitions.

## Open points

[OP-CATEGORIES](../ArcadiaLibraryMapping.md#op-categories), [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items), [OP-MECHANISM](../ArcadiaLibraryMapping.md#op-mechanism) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

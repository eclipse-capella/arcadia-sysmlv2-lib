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
| <a id="fe-02"></a>FE-02 | Exchanged item | `fa::FunctionalExchange.exchangedItems` | Library | the payload of the flow, redefined in the body of the flow: `flow x : FunctionalExchange from <output port> to <input port> { ref item :>> payload : <exchange item> [*]; }` | The exchange item carried by the exchange | P1: the standard `payload` of a flow. The library redefines it so that it is typed by `ExchangeItem`; the exchange redefines it again, so that it stays an `ExchangeItem` |
| <a id="fe-03"></a>FE-03 | Source | derived `fa::FunctionalExchange.sourceFunctionOutputPort` | Library | `end source : Function`; the usage starts from an `out` parameter ([FPORT-02](09-FunctionPort.md#fport-02)) | The function, and its output port, from which the exchange starts | P1 |
| <a id="fe-04"></a>FE-04 | Target | derived `fa::FunctionalExchange.targetFunctionInputPort` | Library | `end target : Function`; the usage ends on an `in` parameter ([FPORT-01](09-FunctionPort.md#fport-01)) | The function, and its input port, where the exchange ends | P1 |
| <a id="fe-05"></a>FE-05 | Exchange categories | `fa::ExchangeCategory` (derived: `fa::FunctionalExchange.categories`) | Deferred – [OP-CATEGORIES](../ArcadiaLibraryMapping.md#op-categories) | none | A named group of functional exchanges, used to simplify diagrams | Not decided yet |
| <a id="fe-06"></a>FE-06 | Several exchanged items (migrated models only) | same as [FE-02](#fe-02) | Library | one typed subset of the payload for each exchange item, in the body of the flow: `ref item :> payload : <exchange item> [0..*];` | The exchange items that an exchange migrated from Capella may carry, not necessarily together | P5: a flow declares a single payload type; the exchange of Capella is kept as one flow. Not used in new models (see Decisions and [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items)) |

The allocation of a functional exchange to a component exchange is described in the EA section, its involvement in a functional chain in [FC-03](10-FunctionalChain.md#fc-03), and realizations in the REAL section.

## Example

From [`examples/concepts/exchanges.sysml`](../../examples/concepts/exchanges.sysml), validated with the SysML v2 pilot implementation.

```
			// FE-01: a functional exchange between two function ports (FE-03, FE-04)
			// FE-02: the exchange item it carries
			flow 'Motion Data' : FunctionalExchange
				from 'Transform Raw Optical Data'.FOP3 to 'Update Pointer Position'.FIP4 {
				ref item :>> payload : 'Motion Vector' [*];
			}
			// FE-06: a functional exchange that carries several exchange items
			flow 'Optical Data' : FunctionalExchange
				from 'Capture Movement'.FOP1 to 'Transform Raw Optical Data'.FIP2 {
				ref item :> payload : 'Raw Optical Data X' [0..*];
				ref item :> payload : 'Raw Optical Data Y' [0..*];
			}
```

## Decisions

- The flow usage connects the `out` and `in` parameters of the functions, which correspond to the function ports of Capella. The flow definition connects the functions, as in standard SysML v2.
- **Rule: one exchange item for each functional exchange.** The Arcadia method recommends a single exchange item on each functional exchange: a function port can carry several exchange items, and each exchange connected to it states the one that it conveys. This mapping makes it the rule for the models built with the library.
- **One exchange item.** The exchange item carried by the exchange is the payload of the flow, redefined in the body of the flow ([FE-02](#fe-02)): this is standard SysML v2, read by any tool. An exchange that carries no exchange item yet has no body. The multiplicity of the payload (`[*]`) is the number of items that one transfer carries, not a number of exchange item types: the exchange carries a single exchange item type.
- Not retained for [FE-02](#fe-02): `flow x : FunctionalExchange of <exchange item> from … to …;`. `of` redefines the payload of `Transfers::Transfer`, not the payload of `FunctionalExchange`: what the flow definition declares about its payload no longer applies, so a type that is not an exchange item is accepted, and an allocated exchange inherits two features named `payload` (warning of the SysML v2 pilot implementation, see the EA section). `of` stays the writing of the flows that have no flow definition of their own, such as the flows owned by a component exchange ([CE-04](12-ComponentExchange.md#ce-04)).
- **Several exchange items: migrated models only.** Capella allows a functional exchange to list several exchange items, which it may carry, not necessarily together. A SysML v2 flow declares a single payload type. A migration keeps such an exchange as one flow, and each exchange item is a typed subset of its payload ([FE-06](#fe-06)). Whether this writing can be removed, a migration then splitting such an exchange, is an open point (see [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items)). The subsets declare the exchange items that are expected; they do not forbid the others. This writing is a convention of this mapping: a tool that does not know it reads a payload typed by `ExchangeItem`.
- Not retained for [FE-06](#fe-06): one flow for each exchange item (standard, but one exchange of Capella becomes several exchanges, with their functional chain involvements, categories and allocations; recorded as a candidate for an evolution of the method, see [ME-ITEMS](../ArcadiaLibraryMapping.md#me-items)); flows nested in the flow, between features nested in the parameters (see [FPORT-04](09-FunctionPort.md#fport-04)); and an item definition that groups the exchange items (it states that they go together).
- In the library, `payload` is redefined (`:>>`), not subset: with a plain subsetting it would stay typed by `Anything`.
- In the Operational Analysis, an Arcadia interaction links two activities directly, without ports. In SysML v2 a flow links an output to an input: the two parameters exist in the model, and tooling may hide them in the Operational Analysis.

## Tooling requirements

- An exchange is displayed as an edge between two function ports; its exchange item is shown in its properties.
- Tooling allows one exchange item at most on a functional exchange. It reports the functional exchanges that carry several exchange items ([FE-06](#fe-06)): they only come from a migration.

## SysML v2 limitations

- A flow has a single payload declaration, with a single type. There is no native way to state that a flow carries either of several item definitions.

## Open points

[OP-CATEGORIES](../ArcadiaLibraryMapping.md#op-categories), [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

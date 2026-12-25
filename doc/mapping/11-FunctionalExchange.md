# Functional Exchange

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Functional Chain](10-FunctionalChain.md) | Next: [Component Exchange](12-ComponentExchange.md)

## Library definition

```
	flow def FunctionalExchange :> ArcadiaElement{
	    private doc /* A generic Arcadia Functional Exchange, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS). */
		ref item :>> payload : ExchangeItem [*];
		end source : Function;
		end target : Function;
	}

	metadata def ExchangeCategory {
		private doc /* A named group of exchanges (functional exchanges, component exchanges or physical links), used to show them
		 * as a single link in synthetic views. A category is written as a named annotation that lists its exchanges:
		 * 'metadata <name> : ExchangeCategory about <exchange>, <exchange>;'. */
		:> annotatedElement : SysML::FlowUsage;
		:> annotatedElement : SysML::InterfaceUsage;
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="fe-01"></a>FE-01 | Functional Exchange (Interaction in Operational Analysis) | `fa::FunctionalExchange` | Library | `flow def FunctionalExchange :> ArcadiaElement`, used as `flow x : FunctionalExchange from <output port> to <input port>;`, owned by the nearest common ancestor of its two functions | A possible interaction between a source function and a destination function, that transmits exchange items through their output and input ports | P1: a functional exchange is a flow |
| <a id="fe-02"></a>FE-02 | Exchanged item | `fa::FunctionalExchange.exchangedItems` | Library | the payload of the flow, redefined in the body of the flow: `flow x : FunctionalExchange from <output port> to <input port> { ref item :>> payload : <exchange item> [*]; }` | The exchange item carried by the exchange | P1: the standard `payload` of a flow. The library redefines it so that it is typed by `ExchangeItem`; the exchange redefines it again, so that it stays an `ExchangeItem` |
| <a id="fe-03"></a>FE-03 | Source | derived `fa::FunctionalExchange.sourceFunctionOutputPort` | Library | `end source : Function`; the usage starts from an `out` parameter ([FPORT-02](09-FunctionPort.md#fport-02)) | The function, and its output port, from which the exchange starts | P1 |
| <a id="fe-04"></a>FE-04 | Target | derived `fa::FunctionalExchange.targetFunctionInputPort` | Library | `end target : Function`; the usage ends on an `in` parameter ([FPORT-01](09-FunctionPort.md#fport-01)) | The function, and its input port, where the exchange ends | P1 |
| <a id="fe-05"></a>FE-05 | Exchange categories | `fa::ExchangeCategory` (derived: `fa::FunctionalExchange.categories`) | Library | `metadata def ExchangeCategory`, used as a named annotation that lists its exchanges: `metadata x : ExchangeCategory about <exchange>, <exchange>;`. Its description and its progress status are written in its body: `metadata x : ExchangeCategory about <exchange> { doc description /* ... */ }`. The categories of an exchange are derived | A named group of exchanges, shown as a single link in synthetic views | P1: a category is an information about the model, used to build views, and not an element of the system; metadata is the standard SysML v2 mechanism for this. P3: a category only stores what cannot be computed, its name and its exchanges |
| <a id="fe-06"></a>FE-06 | Several exchanged items (migrated models only) | same as [FE-02](#fe-02) | Library | one typed subset of the payload for each exchange item, in the body of the flow: `ref item :> payload : <exchange item> [0..*];` | The exchange items that an exchange migrated from Capella may carry, not necessarily together | P5: a flow declares a single payload type; the exchange of Capella is kept as one flow. Not used in new models (see Decisions and [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items)) |
| <a id="fe-07"></a>FE-07 | Exchange mechanism | `information::ExchangeItem.exchangeMechanism` of the exchanged item | Library | a second type of the flow, one of the mechanism definitions of the library: `flow x : FunctionalExchange, <mechanism> from <output port> to <input port> { ref item :>> payload : <exchange item> [*]; }` (see [EI-02](16-ExchangeItem.md#ei-02)) | The communication mechanism used to convey the exchange item | P1, P2: see the Decisions of the [EI section](16-ExchangeItem.md#decisions) |

The allocation of a functional exchange to a component exchange is described in the EA section, its involvement in a functional chain in [FC-03](10-FunctionalChain.md#fc-03), and realizations in the REAL section.

## Example

From [`examples/concepts/exchanges.sysml`](../../examples/concepts/exchanges.sysml), validated with the SysML v2 pilot implementation.

```
			// FE-01: a functional exchange between two function ports (FE-03, FE-04)
			// FE-02: the exchange item it carries
			flow 'Motion Data' : FunctionalExchange
				from 'Transform Raw Optical Data'.'FOP 3' to 'Update Pointer Position'.'FIP 4' {
				ref item :>> payload : 'Motion Vector' [*];
			}
			// FE-06: a functional exchange that carries several exchange items
			flow 'Optical Data' : FunctionalExchange
				from 'Capture Movement'.'FOP 1' to 'Transform Raw Optical Data'.'FIP 2' {
				ref item :> payload : 'Raw Optical Data X' [0..*];
				ref item :> payload : 'Raw Optical Data Y' [0..*];
			}
		}
		// FE-05: an exchange category is a named annotation that lists the functional exchanges it groups
		metadata 'Optical Data Flows' : ExchangeCategory about 'Root Function'::'Optical Data' {
			// ELEM-03: the description of the category
			doc description /* The exchanges that carry optical data. */
		}
```
From [`examples/concepts/exchange-item.sysml`](../../examples/concepts/exchange-item.sysml), validated with the SysML v2 pilot implementation.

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

## Decisions

- The flow usage connects the `out` and `in` parameters of the functions, which correspond to the function ports of Capella. The flow definition connects the functions, as in standard SysML v2.
- **Rule: one exchange item for each functional exchange.** The Arcadia method recommends a single exchange item on each functional exchange: a function port can carry several exchange items, and each exchange connected to it states the one that it conveys. This mapping makes it the rule for the models built with the library.
- **One exchange item.** The exchange item carried by the exchange is the payload of the flow, redefined in the body of the flow ([FE-02](#fe-02)): this is standard SysML v2, read by any tool. An exchange that carries no exchange item yet has no body. The multiplicity of the payload (`[*]`) is the number of items that one transfer carries, not a number of exchange item types: the exchange carries a single exchange item type.
- Not retained for [FE-02](#fe-02): `flow x : FunctionalExchange of <exchange item> from … to …;`. `of` redefines the payload of `Transfers::Transfer`, not the payload of `FunctionalExchange`: what the flow definition declares about its payload no longer applies, so a type that is not an exchange item is accepted, and an allocated exchange inherits two features named `payload` (warning of the SysML v2 pilot implementation, see the EA section). `of` stays the writing of the flows that have no flow definition of their own, such as the flows owned by a component exchange ([CE-04](12-ComponentExchange.md#ce-04)).
- **Several exchange items: migrated models only.** Capella allows a functional exchange to list several exchange items, which it may carry, not necessarily together. A SysML v2 flow declares a single payload type. A migration keeps such an exchange as one flow, and each exchange item is a typed subset of its payload ([FE-06](#fe-06)). Whether this writing can be removed, a migration then splitting such an exchange, is an open point (see [OP-ITEMS](../ArcadiaLibraryMapping.md#op-items)). The subsets declare the exchange items that are expected; they do not forbid the others. This writing is a convention of this mapping: a tool that does not know it reads a payload typed by `ExchangeItem`.
- Not retained for [FE-06](#fe-06): one flow for each exchange item (standard, but one exchange of Capella becomes several exchanges, with their functional chain involvements, categories and allocations; recorded as a candidate for an evolution of the method, see [ME-ITEMS](../ArcadiaLibraryMapping.md#me-items)); flows nested in the flow, between features nested in the parameters (see [FPORT-04](09-FunctionPort.md#fport-04)); and an item definition that groups the exchange items (it states that they go together).
- **Exchange mechanism.** A functional exchange states the exchange mechanism of the exchange item that it carries with a second type, one of the mechanism definitions of the library ([FE-07](#fe-07)): `FlowMechanism`, `EventMechanism`, `OperationMechanism` or `SharedDataMechanism`. An exchange with no second type has no exchange mechanism. The reasons, and the settings of each mechanism, are in the Decisions of the [EI section](16-ExchangeItem.md#decisions).
- In the library, `payload` is redefined (`:>>`), not subset: with a plain subsetting it would stay typed by `Anything`.
- In the Operational Analysis, an Arcadia interaction links two activities directly, without ports. In SysML v2 a flow links an output to an input: the two parameters exist in the model, and tooling may hide them in the Operational Analysis.
- **Exchange categories** ([FE-05](#fe-05)). In Arcadia, exchanges are meant to connect leaf functions only, and synthetic views are computed: functions are grouped in parent functions, and exchanges in categories. A category is what stands for several exchanges in such a view. It is a name and a list of exchanges, and nothing else: the synthetic links are not model elements.
- A category is written as a metadata annotation, because it tells something about elements of the model and not about the system. It is one named element, owned by a package, that lists its exchanges after `about`, as the Capella category does: creating or deleting a category does not change the exchanges. An exchange can belong to several categories, and a category can group exchanges between different pairs of functions.
- A category of functional exchanges is owned by the `Functions` package of its engineering perspective. A category of component exchanges or of physical links is owned by the `Structure` package of its engineering perspective. Capella also allows these two kinds of categories in a component; this is not reproduced, so that each kind of category has a single place.
- One definition, `ExchangeCategory`, is used for the categories of functional exchanges, of component exchanges ([CE-07](12-ComponentExchange.md#ce-07)) and of physical links. It can only annotate flows and interfaces.
- A category has a description and a progress status, like the other elements, although `ExchangeCategory` does not specialize `ArcadiaElement`: both are native SysML v2 ([ELEM-03](01-ArcadiaElement.md#elem-03), [ELEM-07](01-ArcadiaElement.md#elem-07)) and do not come from `ArcadiaElement`. They are written in the body of the annotation: `doc description /* ... */` and `@StatusInfo { ... }`. A category cannot declare attributes of its own: it has no property values.
- Categories are flat, as in Capella. The Arcadia method allows sub-categories, without saying what a parent category contains; they are not reproduced. Synthesis by levels is given by the hierarchy of functions and components.
- `ExchangeCategory` does not specialize `ArcadiaElement` ([ELEM-01](01-ArcadiaElement.md#elem-01)), although a Capella category is a `CapellaElement`. A metadata annotation is a part of the model, and not an element of the system that the model represents: the pilot implementation accepts a metadata definition that specializes an occurrence definition, but this would mix the two levels, and no official example does it.
- Not retained: an `occurrence def` or an `item def`, because a category is not something of the system that exists over time; an `attribute def`, which is a data of the system; one metadata definition for each category, applied to its exchanges (it allows a standard view to filter one category, an empty category and property values, at the cost of a second element and of definitions created in the model); the exchange listing its categories; a category written as a definition that types its exchanges.

## Tooling requirements

- An exchange is displayed as an edge between two function ports; its exchange item and its exchange mechanism ([FE-07](#fe-07)) are shown in its properties.
- Tooling allows one exchange item at most on a functional exchange. It reports the functional exchanges that carry several exchange items ([FE-06](#fe-06)): they only come from a migration.
- [FE-05](#fe-05): the categories of an exchange are computed from the categories that list it.
- [FE-05](#fe-05): a diagram can show the exchanges of the selected categories as category links: the exchanges of a category that have the same source and the same target among the displayed functions (a function that is not displayed is represented by its closest displayed ancestor) are replaced by a single link, named after the category. No link is shown between a function and one of its ancestors. Which categories are shown is a setting of the diagram.
- [FE-05](#fe-05): a category only groups exchanges of the same kind (functional exchanges, component exchanges or physical links); this is checked by tooling.
- [FE-05](#fe-05): a category lists at least one exchange.
- [FE-05](#fe-05): the trace that a Capella transition keeps between a category and the category it comes from in the previous perspective is not translated: it is a transition trace ([REAL-05](15-Realization.md#real-05)).

## SysML v2 limitations

- A flow has a single payload declaration, with a single type. There is no native way to state that a flow carries either of several item definitions.
- [FE-05](#fe-05): `about` takes qualified names (`'Root Function'::'Optical Data'`), not feature chains: `about 'Root Function'.'Optical Data'` is rejected by the pilot implementation. An inherited exchange has to be redefined before it can be listed for one context only.
- [FE-05](#fe-05): a named annotation without `about` annotates its owner; a category without exchange cannot be written.
- [FE-05](#fe-05): an annotation cannot own a new attribute: it only gives values to the attributes declared by its definition. A property value ([ELEM-09](01-ArcadiaElement.md#elem-09)) cannot be added to a category directly; it has to be declared in a metadata definition of the model that specializes `ExchangeCategory`, and the category is then typed by this definition.

## Open points

[OP-ITEMS](../ArcadiaLibraryMapping.md#op-items), [OP-MECHANISM](../ArcadiaLibraryMapping.md#op-mechanism) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

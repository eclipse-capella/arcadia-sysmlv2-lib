# Function Port

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Function](08-Function.md) | Next: [Functional Chain](10-FunctionalChain.md)

## Library definition

None. A function port is a native parameter of the action.

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="fport-01"></a>FPORT-01 | Function Input Port | `fa::FunctionInputPort`, owned by the function (`activity::AbstractAction.inputs`) | Native | `in` parameter of the action, typed by the exchange item it carries ([FPORT-03](#fport-03)) | A place where the function receives something from other functions | P1: recreating port objects would be far from the SysML v2 intent; action parameters are displayed as ports |
| <a id="fport-02"></a>FPORT-02 | Function Output Port | `fa::FunctionOutputPort`, owned by the function (`activity::AbstractAction.outputs`) | Native | `out` parameter of the action, typed by the exchange item it carries ([FPORT-03](#fport-03)) | A place where the function sends something to other functions | Same as [FPORT-01](#fport-01) |
| <a id="fport-03"></a>FPORT-03 | Exchange item of a port | `fa::FunctionInputPort.incomingExchangeItems`, `fa::FunctionOutputPort.outgoingExchangeItems` | Native | the type of the parameter: `out 'FOP 1' : <exchange item>;`. A port that carries no exchange item yet is `out 'FOP 1' [0..*] : ExchangeItem;` | The exchange item that the port receives or sends | P1: a parameter is typed by what goes through it |
| <a id="fport-04"></a>FPORT-04 | Several exchange items on a port | same as [FPORT-03](#fport-03) | Native | `out 'FOP 1' [0..*] : ExchangeItem;` and, beside it, one typed subset for each exchange item: `ref item :> 'FOP 1' : <exchange item> [0..*];` | The exchange items that the port may receive or send, not necessarily together | P5: a parameter has a single type; the port of Capella is kept as one parameter (see Decisions and [ME-ITEMS](../ArcadiaLibraryMapping.md#me-items)) |

## Example

From [`examples/concepts/function.sysml`](../../examples/concepts/function.sysml), validated with the SysML v2 pilot implementation.

```
			action 'Capture Movement' : Function {
				// FPORT-02: an output port named 'FOP 1'; FPORT-03: it carries the exchange item 'Raw Optical Data'
				out 'FOP 1' : 'Raw Optical Data';
			}
			action 'Transform Raw Optical Data' : Function {
				// FPORT-01: an input port named 'FIP 1'
				in 'FIP 1' : 'Raw Optical Data';
			}
```

`FOP 1` is the name of the port in Capella. It is typed by the exchange item that it carries. An exchange item is declared once, in the data package, and it types the ports and the exchanges that carry it, as in Arcadia.

From [`examples/concepts/exchanges.sysml`](../../examples/concepts/exchanges.sysml), validated with the SysML v2 pilot implementation.

```
			action 'Capture Movement' : Function {
				// FPORT-04: a function port that carries several exchange items
				out 'FOP 1' [0..*] : ExchangeItem;
				ref item :> 'FOP 1' : 'Raw Optical Data X' [0..*];
				ref item :> 'FOP 1' : 'Raw Optical Data Y' [0..*];
			}
```

## Decisions

- Function ports are not recreated as objects of the library: they are the `in` and `out` parameters of the action.
- **One exchange item.** The parameter is typed by the exchange item ([FPORT-03](#fport-03)): this is standard SysML v2, read by any tool.
- **Several exchange items.** In Capella a function port declares the list of the exchange items that may go through it, not necessarily together. A SysML v2 parameter has a single type. The port is kept as one parameter, typed by the general `ExchangeItem`, and each exchange item it declares is a typed subset of the parameter, written beside it ([FPORT-04](#fport-04)). The subsets declare the exchange items that are expected; they do not forbid the others. This writing is a convention of this mapping: a tool that does not know it reads a parameter typed by `ExchangeItem`. Each functional exchange connected to such a port conveys one of these exchange items (see the Decisions of the [FE section](11-FunctionalExchange.md#decisions)).
- Not retained for [FPORT-04](#fport-04): one parameter for each exchange item (standard, but one port of Capella becomes several ports, and an exchange that carries several exchange items becomes several exchanges; recorded as a candidate for an evolution of the method, see [ME-ITEMS](../ArcadiaLibraryMapping.md#me-items)); directed features nested in the parameter (the port becomes an item that contains its exchange items); an item definition that groups the exchange items (it states that they go together); and a common supertype created for the port (a type that Capella does not have).
- SysML v2 allows `in`, `out` and `inout` parameters. In Arcadia, a function port is either an input port or an output port: only `in` and `out` are used. `inout` parameters are recorded as a candidate for an evolution of the method (see [ME-INOUT](../ArcadiaLibraryMapping.md#me-inout)).

## Tooling requirements

- Parameters are displayed as oriented ports on the functions.
- [FPORT-04](#fport-04): the typed subsets of a port are not displayed as ports; they are shown as the exchange items of the port. Tooling moves from the [FPORT-03](#fport-03) writing to the [FPORT-04](#fport-04) writing when a second exchange item is added to a port, and back.
- A function port is an `in` or an `out` parameter. Tooling does not create `inout` parameters on functions and reports them as errors.

## SysML v2 limitations

- An action parameter has a single type. There is no native way to state that a parameter carries either of several item definitions: the parameter sets of SysML v1 have no equivalent in SysML v2.

## Open points

[OP-ITEMS](../ArcadiaLibraryMapping.md#op-items) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

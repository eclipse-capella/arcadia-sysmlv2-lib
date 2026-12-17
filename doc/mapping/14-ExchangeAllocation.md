# Exchange Allocation

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Component Port](13-ComponentPort.md) | Next: [Realization](15-Realization.md)

## Library definition

```
    allocation def ExchangeAllocation :> ArcadiaElement {
	    private doc /* A generic Arcadia Exchange Allocation, used across all Arcadia engineering perspectives.
	     * An Exchange Allocation is owned by the Component Exchange it allocates to, and is written
	     * 'allocation : ExchangeAllocation allocate <functional exchange> to self;'. */
        end functionalExchange : FunctionalExchange;
        end componentExchange : ComponentExchange;
    }
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="ea-01"></a>EA-01 | Allocation of a functional exchange to a component exchange | `fa::ComponentExchangeFunctionalExchangeAllocation`, owned by the component exchange (`fa::ComponentExchange.ownedComponentExchangeFunctionalExchangeAllocations`) | Library | `allocation def ExchangeAllocation :> ArcadiaElement`, used as `allocation : ExchangeAllocation allocate <functional exchange> to self;` in the component exchange | The content of the interfaces between components is based on the functional content, through these allocations | P1: native allocation. P3: a thin typing that lets tools recognize an Arcadia exchange allocation |
| <a id="ea-02"></a>EA-02 | Allocated functional exchange | derived `allocatedFunctionalExchange` | Library | `end functionalExchange : FunctionalExchange` (source of the allocation) | The functional exchange that is allocated | P1 |
| <a id="ea-03"></a>EA-03 | Allocating component exchange | derived `allocatingComponentExchange` | Library | `end componentExchange : ComponentExchange` (target of the allocation) | The component exchange it is allocated to | P1 |

## Example

From [`examples/concepts/exchanges.sysml`](../../examples/concepts/exchanges.sysml), validated with the SysML v2 pilot implementation.

```
			interface cable : ComponentExchange
				connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
				// CE-04: exchange items conveyed by the component exchange: one flow for each exchange item
				flow of 'Raw Optical Data X' from cp1.rawOpticalDataX to cp2.rawOpticalDataX;
				flow of 'Raw Optical Data Y' from cp1.rawOpticalDataY to cp2.rawOpticalDataY;
				// EA-01: the functional exchange allocated to the component exchange
				allocation : ExchangeAllocation allocate 'Root Function'.'Optical Data' to self;
			}
```

## Decisions

- **Ownership.** An exchange allocation is owned by the component exchange it allocates to, and designates it with `self`. This mirrors Capella, where the allocation object is owned by the component exchange, and it keeps the allocation next to the element it describes when the exchange is copied, deleted or compared. See the general ownership rule in the REAL section.
- **Alternative not retained:** owning the allocation in the part that owns the interface, as the Annex A model of the specification does. The component exchange is preferred so that the owner is the same in all Arcadia allocations.
- **Why a dedicated allocation definition.** SysML v2 has a generic allocation, whose two ends are typed by `Anything`: a functional exchange can be allocated to a component exchange with a plain `allocate`. `ExchangeAllocation` only types the ends, makes the allocation an `ArcadiaElement`, and lets tools recognize it among other allocations. Nothing is defined for the allocation of functions to components, because SysML v2 has a dedicated relation for it (`perform`).
- **Allocation element rather than a reference.** The library has no reference to the allocated functional exchanges on `ComponentExchange`: the list is computed from the allocations. Reasons: one single source of truth; it is the SysML v2 idiom (the Annex A model allocates a flow usage to an interface usage); in Capella the link is an object and the reference is derived, so a migration is one object to one allocation, which can carry a description and a status; one identifiable element per allocation when models are compared; same policy as for realizations.
- **Not a `perform`.** A component exchange does not perform the functional exchanges it carries: carrying an exchange and performing an action are two different relations. A flow is an action in SysML v2, but a `perform` would make the transfer a step of the connection. The allocation is the standard link between a flow and the connection that carries it.

## Tooling requirements

- The allocated functional exchanges of a component exchange are computed from the allocations ([CE-05](12-ComponentExchange.md#ce-05)).
- Tooling checks that an Exchange Allocation goes from a functional exchange to a component exchange: the language does not reject an allocation whose ends are of another kind (see below).
- Tooling checks that the allocation is consistent with the method: the source and target functions of the functional exchange are performed by the components at the two ends of the component exchange, or by their sub-components through delegations, and the exchange items of the functional exchange go through the ports of the component exchange.

## SysML v2 limitations

- A functional exchange can be allocated to several component exchanges, for instance along a component exchange and the delegations to the sub-components. Each allocation is stored, but the language does not define the meaning of an exchange that goes through a series of connections, and the order in which it goes through them is not stated.
- The pilot implementation does not check the types of the ends of an allocation: a component exchange allocated to a functional exchange (ends swapped) is accepted, with only warnings that come from the type added to the ends, as for a [Deployment](07-Deployment.md#sysml-v2-limitations).
- Not verified: whether a derived list can be expressed natively in SysML v2. It is computed by tooling here.
- A functional exchange that declares its exchange item with `of` ([FE-02](11-FunctionalExchange.md#fe-02)) gives the pilot implementation the warning "Duplicate of inherited member name 'payload'" when it is allocated (EA-01). The `payload` declared by `of` redefines `Transfers::Transfer::payload`, not the `payload` of the flow definition, so the end `functionalExchange` of the allocation, typed by `FunctionalExchange` and referencing the exchange, inherits two features with that name. This comes from the language, not from the library (the same warning is reported with a plain flow definition; see the OMG issues SYSML2_-363, SYSML21-237 and KERML11-197). The warning is accepted in `ci/known-warnings.txt`. It is not reported for an exchange written with several exchange items (FE-06) or without exchange item.

## Open points

None.

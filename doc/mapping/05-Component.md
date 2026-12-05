# Component

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Packages](04-Packages.md) | Next: [Node and Behavior Components](06-NodeAndBehaviorComponents.md)

## Library definition

```
	part def Component :> ArcadiaElement {
		private doc /* A generic Arcadia component, used across all Arcadia engineering perspectives (in the EPBS, as a ConfigurationItem). */
    	attribute isActor : Boolean default false;
    	attribute isHuman : Boolean default false;
    	alias allocatedFunctions for performedActions;
		alias subComponents for subparts;
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="comp-01"></a>COMP-01 | Operational Entity / Actor, System Component, Logical Component, Physical Component | `oa::Entity`, `ctx::SystemComponent`, `la::LogicalComponent`, `pa::PhysicalComponent` (all `cs::Component`) | Library | `part def Component :> ArcadiaElement`, used as `part x : Component` | A constituent of the system or an external entity | P1: a component is a part. P6: one type for all perspectives; the perspective is given by the enclosing `ArcadiaPackage` |
| <a id="comp-02"></a>COMP-02 | Is Actor | `cs::Component.actor` | Library | `attribute isActor : Boolean default false` | The component is external to the system of interest | P3: property needed by Arcadia, no native equivalent |
| <a id="comp-03"></a>COMP-03 | Is Human | `cs::Component.human` | Library | `attribute isHuman : Boolean default false` | The component is a human | P3 |
| <a id="comp-04"></a>COMP-04 | Nature (Node / Behavior) | `pa::PhysicalComponent.nature` | Typing | type `NodeComponent` or `BehaviorComponent` (see [NODE-01](06-NodeAndBehaviorComponents.md#node-01), [NODE-02](06-NodeAndBehaviorComponents.md#node-02)) | Distinguishes a Physical Node from a Physical Behavior | P1: expressed by the type, not by an attribute |
| <a id="comp-05"></a>COMP-05 | Kind (hardware, software, person…) | `pa::PhysicalComponent.kind` (enum `PhysicalComponentKind`, 14 literals) | Not translated – replaced by property values | none | Category of a Physical Component, from a fixed list | P4: in Capella, a hard-coded list that only fills a field of the properties of the component; it is not used by diagrams or validation rules. It is rarely used in projects, and those that use it define their own classification as property values (see the PV section). It is therefore not translated, and can be added later if this decision changes |
| <a id="comp-06"></a>COMP-06 | Abstract | `capellacore::GeneralizableElement.abstract` | Not translated – replaced by REC/RPL | none | Abstract actor meant to be specialized (used with Generalizations) | P4: absent from the method, only available on actors in Capella, created before REC/RPL, which replaces it (see [Replicable Elements](27-ReplicableElements.md)) |
| <a id="comp-07"></a>COMP-07 | Generalized Components | `capellacore::GeneralizableElement.ownedGeneralizations` (derived: `super`, `sub`) | Not translated – replaced by REC/RPL | none | A component specializes another one (mostly actors) | Same as [COMP-06](#comp-06) |
| <a id="comp-08"></a>COMP-08 | Allocated Functions | `fa::AbstractFunctionalBlock.ownedFunctionalAllocation` (derived: `allocatedFunctions`, and per perspective `allocatedOperationalActivities`, `allocatedSystemFunctions`, `allocatedLogicalFunctions`, `allocatedPhysicalFunctions`) | Library | `perform <function>`; `alias allocatedFunctions for performedActions` | The functions allocated to the component: its behavior | P1: native `perform`; alias kept because it is a key Arcadia relationship. The alias does not restrict `performedActions`: the allocated functions are the performed actions that are typed by `Function` |
| <a id="comp-09"></a>COMP-09 | Sub-components | `cs::Part` typed by a component owned through `ownedEntities`, `ownedSystemComponents`, `ownedLogicalComponents`, `ownedPhysicalComponents` (derived: `subEntities`, `subLogicalComponents`, `subPhysicalComponents`) | Library | nested `part`; `alias subComponents for subparts` | Components directly contained (one level) | P1: native part nesting. A Capella component and its part are one `part` usage, which assumes that each component is typed by one part only; the reuse of a component by several parts is to be decided with [OP-REC](../ArcadiaLibraryMapping.md#op-rec) |
| <a id="comp-10"></a>COMP-10 | Allocated Roles (OA) | `oa::Entity.ownedRoleAllocations` (derived: `allocatedRoles`); the activities allocated to a role, `oa::Role.ownedActivityAllocations` (`oa::ActivityAllocation`) | Not translated – replaced by definition/usage | none | Roles avoid duplicating activities performed by several entities | P4: rarely used. Roles are not mapped as model elements: some cases of reuse can be written with definitions and usages, without keeping the full meaning of a role played by an operational entity |

## Example

From [`examples/concepts/component.sysml`](../../examples/concepts/component.sysml), validated with the SysML v2 pilot implementation.

```
	// COMP-01, COMP-02, COMP-03: a human actor
	part computerUser : Component {
		:>> isActor = true;
		:>> isHuman = true;
		// COMP-08: allocated function
		perform 'Root Function'.'Use Mouse';
	}

	part system : Component {
		// COMP-09: sub-component (one level)
		part 'Optical Sensor Unit' : Component {
			perform 'Root Function'.'Capture Movement';
		}
	}
```

## Decisions

- A component and its part are one element in this approach: a component of Capella that is typed by several parts is written once. The reuse of a component by several parts is left to [OP-REC](../ArcadiaLibraryMapping.md#op-rec).
- One single type represents the components of all engineering perspectives (P6). Whether a component is Operational, System, Logical or Physical follows from the closest enclosing package annotated with `ArcadiaPackage`.
- The sub-components of a component are the parts it owns directly plus those owned by its nested packages (see the PKG section). The alias `subComponents` (the native `subparts`) only gives the parts owned directly: the parts of a nested package are not features of the component, so the complete list is computed by tooling.
- `subparts` is not restricted to components. The alias also gives the parts that are not components, such as the views owned by the component (see [VIEW-05](21-Views.md#view-05)): tooling leaves them out when it computes the sub-components. A redefinition that restricts `subparts` to `Component` was considered and not retained: the pilot implementation does not enforce it, and it would question the views nested in components. No computed feature is added to the library for this either: derived information is computed by tooling.
- A component can own properties typed by the data model: they are written as attributes of the component (see [DATA-32](24-DataModel.md#data-32)).

## Tooling requirements

- [COMP-02](#comp-02), [COMP-03](#comp-03): editable as booleans; they drive the icon and the color of the component. The two flags are edited independently of each other. Changing `isActor` changes only the flag: the component keeps its container, its nature (see [COMP-04](#comp-04)), its sub-components, ports, allocated functions and exchanges. A component can be turned into an actor and back again, for example when a component of the system is reused as an external actor.
- [COMP-03](#comp-03): a human component contains no component, no actor, no part and no package of components, in every perspective. In the Physical Architecture it can still host deployed Behavior Components (see the [Deployment](07-Deployment.md) section). Tooling refuses to set `isHuman` to `true` on a component that has sub-components, and offers no way to create a sub-component in a human component.
- [COMP-02](#comp-02), [COMP-09](#comp-09): in the Operational Analysis, a component is an Operational Entity when `isActor` is `false` and an Operational Actor when `isActor` is `true`; an Operational Actor is normally human and contains no component. In the other perspectives an actor can contain components and actors, and a component can contain actors.
- [COMP-09](#comp-09): the root component of the System Analysis (the System) contains no component.
- Tooling does not create a situation that breaks one of the rules above; validation reports such a situation.
- [COMP-08](#comp-08): allocated functions are shown inside the component in architecture diagrams, and listed in its properties.
- [COMP-09](#comp-09): the list of sub-components is computed, not entered by the user.

## SysML v2 limitations

None.

## Open points

None.

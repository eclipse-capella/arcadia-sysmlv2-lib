# ArcadiaElement

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Introduction](../ArcadiaLibraryMapping.md) | Next: [ArcadiaPackage](02-ArcadiaPackage.md)

## Library definition

```
    abstract occurrence def ArcadiaElement {
    	private doc /* Reusable structure shared by all Arcadia elements.*/
    }
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="elem-01"></a>ELEM-01 | Common ancestor of all model elements | `capellacore::CapellaElement` and its inheritance hierarchy | Library | `abstract occurrence def ArcadiaElement`, specialized by every definition of the library, except the metadata definitions, the enumeration and the view definitions | What all Arcadia elements have in common | P3: one top-level definition shared by all the concepts of the library |
| <a id="elem-02"></a>ELEM-02 | Name | `modellingcore::AbstractNamedElement.name` | Native | declared name of the element | Name of the element | P1 |
| <a id="elem-03"></a>ELEM-03 | Description | `capellacore::CapellaElement.description` | Native | `doc description /* ... */` | Rich text description of the element (HTML in Capella) | P1: a documentation named `description`, so that it is told apart from other `doc` of the element. The text of the `doc` is Markdown, which is the format that tools read and write for the rich text of a description |
| <a id="elem-04"></a>ELEM-04 | Summary | `capellacore::CapellaElement.summary` | Not translated – rarely used | none | Short description of the element | P4 |
| <a id="elem-05"></a>ELEM-05 | Visible in Documentation | `modellingcore::PublishableElement.visibleInDoc` | Not translated – out of library scope | none | The element appears in the generated documentation | A setting for document generation, not an Arcadia concept |
| <a id="elem-06"></a>ELEM-06 | Visible for Traceability | `modellingcore::PublishableElement.visibleInLM` | Not translated – legacy | none | The element is visible for traceability tools | P4 |
| <a id="elem-07"></a>ELEM-07 | Progress Status | `capellacore::CapellaElement.status` | Native | metadata annotation `@StatusInfo { status = StatusKind::... ; }` | Review status of the element | P1: standard SysML v2 metadata |
| <a id="elem-08"></a>ELEM-08 | Review | `capellacore::CapellaElement.review` | Not translated – rarely used | none | Free text about the review of the element | P4: rarely used, and not sufficient to manage reviews |
| <a id="elem-09"></a>ELEM-09 | Property Values and Property Value Groups | `capellacore::CapellaElement.ownedPropertyValues`, `appliedPropertyValues`, `ownedPropertyValueGroups`, `appliedPropertyValueGroups` | Native | attribute usages (see the PV section) | User-defined values attached to an element | P1 |
| <a id="elem-10"></a>ELEM-10 | Identifier | `modellingcore::ModelElement.id` | Native | `Element::aliasIds` of the SysML v2 element | Technical identifier of the element, set on every element | P1: the attribute that SysML v2 provides for identifiers given by other tools. P3: nothing is added to the library |
| <a id="elem-11"></a>ELEM-11 | System identifier | `modellingcore::ModelElement.sid` | Not translated – out of library scope | none | Identifier of the element of another model from which the element was created, written by the system to subsystem transition | A technical trace of a transition tool, between two models |
| <a id="elem-12"></a>ELEM-12 | Constraints | `modellingcore::ModelElement.ownedConstraints` (`capellacore::Constraint`, `constrainedElements`) | Native | a constraint written as an expression: `assert constraint <name> { <expression> }`, owned by the element it constrains; a constraint written as text: `comment <name> about <constrained elements> /* <text> */` | An expectation to be fulfilled by one or several model elements | P1: a SysML v2 constraint is a Boolean expression. A text cannot be evaluated: it is a comment, and `about` designates the constrained elements, which can be several |
| <a id="elem-13"></a>ELEM-13 | Features | `capellacore::CapellaElement.features` | Not translated – rarely used | none | Enumeration literals attached to an element | P4 |
| <a id="elem-14"></a>ELEM-14 | Progress status enumeration | `capellacore::EnumerationPropertyType` `ProgressStatus` of the project | Not translated – replaced by [ELEM-07](#elem-07) | none | The list of status values that Capella offers | The values are given by `StatusKind` |
| <a id="elem-15"></a>ELEM-15 | Model information | `capellacore::ModelInformation` (model version, references to libraries) | Not translated – tool data | none | Version of the model and references to the libraries it uses | Technical data of the Capella project. The libraries and the references between models are handled with the reuse of models ([OP-REC](../ArcadiaLibraryMapping.md#op-rec)) |
| <a id="elem-16"></a>ELEM-16 | Project approach | `capellacore::KeyValue` `projectApproach = SingletonComponents` | Not translated – out of library scope | none | The Capella project is built with single components | It is the assumption of [COMP-09](05-Component.md#comp-09): a component and its part are one element. Another value is not translated |
| <a id="elem-17"></a>ELEM-17 | Trace between elements (generic trace, justification link) | `capellacommon::GenericTrace`, `capellacommon::JustificationLink` (`modellingcore::TraceableElement.outgoingTraces`, owned by the source through `capellacore::CapellaElement.ownedTraces`) | Native | a dependency owned by the source element and that names it as its source: `dependency from <source> to <target>;`; a justification link: `dependency from <source> to <target> { doc /* Justification link */ }` | A link that the modeler draws between two elements, often across engineering perspectives, to keep a traceability that no other relation expresses | P1: the native relation for a trace without other meaning, as for the traces between requirements ([REQ-07](17-Requirements.md#req-07)). P4: found in the models looked at (generic traces between functions of two perspectives, justification links from logical components and exchanges to system functions and exchanges). The transition traces are another concept ([REAL-05](15-Realization.md#real-05)) |

## Example

From [`examples/concepts/arcadia-element.sysml`](../../examples/concepts/arcadia-element.sysml), validated with the SysML v2 pilot implementation.

```
	// ELEM-01: every Arcadia element specializes ArcadiaElement (here through Component)
	// ELEM-02: name
	part 'Optical Sensor Unit' : Component {
		// ELEM-03: description
		doc description /*Captures surface movement using optical detection.*/
		// ELEM-07: progress status
		@StatusInfo {status = StatusKind::tbd;}
		// ELEM-09: property value
		attribute 'Mass' = 0.4 [kg];
		// ELEM-12: a constraint written as an expression, owned by the element it constrains
		assert constraint 'Light enough' { 'Mass' <= 0.5 [kg] }
	}
	part 'Sensor Board' : Component {
		// ELEM-17: traces drawn by the modeler, a generic trace and a justification link
		dependency from 'Sensor Board' to 'Optical Sensor Unit';
		dependency from 'Sensor Board' to 'Optical Sensor Unit'::Mass { doc /* Justification link */ }
	}
	part 'Mouse Controller' : Component;
	// ELEM-12: a constraint written as text: a comment about the constrained elements
	comment 'Same supplier' about 'Optical Sensor Unit', 'Mouse Controller'
		/* The sensor unit and the controller come from the same supplier. */
```

## Decisions

- `ArcadiaElement` is abstract. The other definitions of the library (Component, Function…) are not, so that semantic metadata can be defined on them later. No semantic metadata is defined for now: writing `#component part x` instead of `part x : Component` brings little to the user, and tool support is uncertain.
- Some definitions of the library do not specialize `ArcadiaElement`: the metadata definitions (`ArcadiaPackage`, `ExchangeCategory`), because a metadata annotation is a part of the model and not an element of the system that the model represents; the enumeration of the engineering perspectives, which is a value; and the view definitions, which are kinds of diagrams.
- An element can have several `doc`. The one that holds the Capella description is named `description`.
- Default mapping of the Capella progress status to `StatusKind`: DRAFT = `tbd`, TO BE REVIEWED = `tbr`, TO BE DISCUSSED = `tbc`, REWORK NECESSARY = `open`, UNDER REWORK = `open`, REVIEWED OK = `done` (the literal is named REVIEWED in some models).
- The elements realized by an element, and those that realize it, are not properties of the element: they are `Realization` allocations (see the REAL section).
- **Identifier.** The Capella identifier is not an Arcadia concept, so the library has no property for it. It is kept in `aliasIds`, the attribute of every SysML v2 element that holds the identifiers given by other tools: the element can then be related to its Capella element, and the information that is not kept (for example the transition traces, see [REAL-05](15-Realization.md#real-05)) can still be found in the Capella model. `aliasIds` accepts several values: a component usage comes from a Capella component and from its part, and keeps both identifiers. The identifier is not used as the `elementId` of the SysML v2 element (one value only, and some old Capella identifiers are not UUIDs), nor as its short name (visible and editable by the user, and usable as a name). A model created directly in SysML v2 has no such identifier.
- **Constraints** ([ELEM-12](#elem-12)). Arcadia defines a constraint as an expectation to be fulfilled by one or several model elements. A constraint that can be evaluated is a SysML v2 constraint, with its expression. A constraint written as text is a comment about the elements it constrains: a constraint without expression would be read as true by an analysis tool. Not retained: a requirement owned by the element (a `satisfy` would state that the element fulfils it), a constraint whose only content is a `doc`.
- **System identifier.** `sid` is not translated: it designates an element of another model, not the element itself, so it is not added to `aliasIds`.
- **Traces drawn by the modeler** ([ELEM-17](#elem-17)). A generic trace and a justification link of Capella only say that the modeler relates two elements. They are written as a native dependency, owned by the source element as in Capella, so that a tool can show it from the source. The dependency names its source element: `self` is not used, because a dependency relates model elements and `self` would designate the feature `self` of the standard library, the same for every trace. The justification link is kept apart with a `doc` on the dependency rather than with a definition of the library: the method does not give it a meaning that a tool could use (P3).

## Tooling requirements

- [ELEM-02](#elem-02): the name is the label shown on diagrams and in the properties of the element.
- [ELEM-02](#elem-02): when an element that has no name in Capella needs one in SysML v2, tools give it a name as follows:

| Element | Generated name |
| --- | --- |
| Control node of a functional chain | `<KIND> n` (`OR 1`, `AND 1`, `ITERATE 1`), numbered per kind and per chain |
| Reference to an element in a functional chain | the name of the referenced element, followed by a number when it is repeated ([FC-02](10-FunctionalChain.md#fc-02)) |
| Transition | none, unless a realization designates it: `<source> to <target>` ([MS-15](25-ModesAndStates.md#ms-15)) |
| `entry`, `do`, `exit` action of a state with several functions | none ([MS-12](25-ModesAndStates.md#ms-12)) |
| Region of a parallel state | the name of the region ([MS-03](25-ModesAndStates.md#ms-03)) |
| Emulated history | `<composite state> Modes` or `States`, `<composite state> last`, `<composite state> resuming` ([MS-06](25-ModesAndStates.md#ms-06)) |
| Created function output port, function input port, component port | `FOP n`, `FIP n`, `CP n`, as Capella names them |
- [ELEM-03](#elem-03): rich text editing of the description.
- [ELEM-07](#elem-07): the status is selected in a list.
- [ELEM-10](#elem-10): tools keep the values of `aliasIds` when the element is saved, moved or exported.

## SysML v2 limitations

- An enumeration of a library cannot be redefined. A project that wants its own status values has to define its own enumeration.
- The textual notation carries neither `elementId` nor `aliasIds`: the Capella identifier ([ELEM-10](#elem-10)) is lost when a model is exchanged as text (the pilot implementation gives a new `elementId` each time it reads the same text). It is kept by the exchange formats that serialize the model elements.

## Open points

None.

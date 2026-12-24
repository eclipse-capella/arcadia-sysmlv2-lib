# Property values

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Mission](19-Mission.md) | Next: [Views](21-Views.md)

## Library definition

None. Property values are not part of the library: they are native SysML v2 attributes owned by the element. This section documents the convention, so that all tools handle them in the same way.

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="pv-01"></a>PV-01 | Property Value (String, Integer, Float, Boolean) | `capellacore::StringPropertyValue`, `IntegerPropertyValue`, `FloatPropertyValue`, `BooleanPropertyValue`, owned by the element (`capellacore::CapellaElement.ownedPropertyValues`) | Native | attribute usage owned by the element, with its value: `attribute 'Safety Class' : Integer = 2;`. String, Integer, Float and Boolean property values are typed by `String`, `Integer`, `Real` and `Boolean` | A user-defined value attached to an element, inside a group or not | P1: no Arcadia-specific concept is needed |
| <a id="pv-02"></a>PV-02 | (no Capella counterpart: Capella property values have no unit) | none | Native | a unit in the value of the attribute: `attribute 'Mass' = 0.4 [kg];` | A physical quantity | P1: units are expected in SysML v2 models and come from the standard SI library |
| <a id="pv-03"></a>PV-03 | Property Value Group | `capellacore::PropertyValueGroup` (`capellacore::CapellaElement.ownedPropertyValueGroups`) | Native | attribute usage without type, that contains attribute usages: `attribute 'Budget' { attribute 'Power' = 2.5 [W]; }` | A named set of property values | P1: a Capella group is only a container of values, not a definition, so no attribute definition is needed |
| <a id="pv-04"></a>PV-04 | Description of a property value | `capellacore::CapellaElement.description` | Native | `doc description /* ... */` inside the attribute | Free text that describes the property value | P1: same as for the description of other elements ([ELEM-03](01-ArcadiaElement.md#elem-03)) |
| <a id="pv-05"></a>PV-05 | Enumeration property values | `capellacore::EnumerationPropertyValue`, `EnumerationPropertyType`, `EnumerationPropertyLiteral` | Native | `enum def` for the type, and an attribute typed by it whose value is one of its literals: `attribute 'Criticality' : 'Property Types'::'Criticality Level' = 'Property Types'::'Criticality Level'::high;` | A property value whose value is a literal of a user-defined list | P1: SysML v2 enumeration definitions; as for the other property values, nothing is added to the library |
| <a id="pv-06"></a>PV-06 | Shared property values, applied to elements | `capellacore::CapellaElement.appliedPropertyValues`, `appliedPropertyValueGroups`, `capellacore::PropertyValuePkg` | Not translated – rarely used | none | Property values defined in a package and applied to several elements by reference | P4: none of the reference models looked at applies a shared value to another element. A value applied to its owner is the value written by [PV-01](#pv-01) |
| <a id="pv-07"></a>PV-07 | Property values defined with the PVMT add-on | none in the Capella core metamodel | Not translated – out of library scope | none | Domains, groups and scopes defined with an add-on | An add-on, not native Capella |

## Example

From [`examples/concepts/property-values.sysml`](../../examples/concepts/property-values.sysml), validated with the SysML v2 pilot implementation.

```
	part 'Optical Sensor Unit' : Component {
		// PV-01: a property value
		attribute 'Safety Class' : Integer = 2;
		// PV-02: a physical quantity, with its unit; PV-04: its description
		attribute 'Mass' = 0.4 [kg] {
			doc description /*Mass of the module without cable.*/
		}
		// PV-03: a property value group
		attribute 'Budget' {
			attribute 'Power' = 2.5 [W];
		}
		// PV-05: an enumeration property value, typed by an enumeration definition
		attribute 'Criticality' : 'Property Types'::'Criticality Level' = 'Property Types'::'Criticality Level'::high;
	}

	package 'Property Types' {
		// PV-05: the enumeration type
		enum def 'Criticality Level' {
			enum low;
			enum medium;
			enum high;
		}
	}
```

## Decisions

- **Models created in SysML v2.** Every property value is an attribute. A physical quantity carries a unit in its value (`[kg]`, `[W]`). A quantity type of the ISQ library (for example `MassValue`) can be used but is optional. Values without dimension use `Real`, `Integer`, `String` or `Boolean`.
- **Enumerations.** The enumeration type is an `enum def`, owned by a package (a Capella Property Value Pkg is a plain package) or by the element that owns it in Capella. The attribute is typed by the `enum def` and its value is one of the literals; an attribute without value stays possible. The enumeration type that holds the progress statuses of a Capella project is not translated this way: the status is handled as described in [ELEM-07](01-ArcadiaElement.md#elem-07).
- SysML v2 attributes can express more than Capella property values (computed values, conversions, multiple values, constraints). This section only describes the conversion from Capella.
- Property values on packages are not covered (see [PKG-11](04-Packages.md#pkg-11)).
- **Shared property values** ([PV-06](#pv-06)) are not translated. If a need appears, a shared value can be written once in a package and referenced by each element, which keeps one definition for all of them: `ref attribute 'Safety Class' : Integer = 'Property Values'::'Safety Class';` (accepted by the pilot implementation).

## Tooling requirements

- Property values are shown in a dedicated part of the properties of the element; the unit is part of the value.

## SysML v2 limitations

- With the pilot implementation, an ISQ quantity type is not checked against the unit: `attribute m : MassValue = 3.0 [s];` raises no warning.
- Two attributes with the same name in the same element give a warning.
- An attribute that has the same name as its enumeration type does not resolve the type when the type is not qualified (`attribute Criticality : Criticality = ...` is an error with the pilot implementation); hence the qualified name.
- A value that is not a literal of the enumeration type gives a warning with the pilot implementation ("Bound features should have conforming types").
- The body of an `enum def` only takes enumeration values and annotations: a property value cannot be owned by an enumeration (or by a Boolean type with literals, written as an `enum def`), as PV-01 does for the other elements (`attribute` in an `enum def` is an error with the pilot implementation). Such a value is not mapped.
- Unit symbols come from the SI library: `kg`, `W`, `mm` and `g` exist, but not all prefixed symbols are predefined (`ms` is written `milli*s`, and the degree Celsius is `'°C'`). Units outside SI need an import, for example `USCustomaryUnits`.

## Open points

None.

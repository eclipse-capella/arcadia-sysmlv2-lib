# Requirements

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Exchange Item](16-ExchangeItem.md) | Next: [Capability](18-Capability.md)

## Library definition

None. The library has no requirement concept: Arcadia models use the native SysML v2 `requirement` as is. The Capella core metamodel has no requirement concept either, so there is no Capella column in the table below.

## Mapping

| ID | Need | Treatment | In SysML v2 |
| --- | --- | --- | --- |
| <a id="req-01"></a>REQ-01 | A requirement | Native | `requirement`, in the `Requirements` package of an engineering perspective |
| <a id="req-02"></a>REQ-02 | Identifier of a requirement | Native | short name: `requirement <'R1.1'> Optical` |
| <a id="req-03"></a>REQ-03 | Statement of a requirement (the "shall" statement) | Native | `doc` of the requirement |
| <a id="req-04"></a>REQ-04 | Status of a requirement | Native | `@StatusInfo` metadata, optional |
| <a id="req-05"></a>REQ-05 | Organization of the requirements | Native | sub-packages of `Requirements`. A requirement nested in a requirement is a sub-requirement: the parent requires it |
| <a id="req-06"></a>REQ-06 | Link between a requirement and a model element | Native | `satisfy <requirement>;` owned by the satisfying element |
| <a id="req-07"></a>REQ-07 | Trace between requirements | Native | for a derivation, a derivation connection of the `RequirementDerivation` library: `#derivation connection { end #original ::> ...; end #derive ::> ...; }`; for a simple trace, a dependency: `dependency from <requirement> to <requirement>;` |

## Example

From [`examples/concepts/requirements.sysml`](../../examples/concepts/requirements.sysml), validated with the SysML v2 pilot implementation.

```
			requirement <'R1'> 'Movement Capture' {
				doc /* The mouse shall capture its movement */
				// REQ-05: a nested requirement is a sub-requirement, required by its parent
				requirement <'R1.1'> Optical {
					doc /* The mouse shall capture movement using optical detection */
					// REQ-04: status
					@StatusInfo {status = StatusKind::tbd;}
				}
			}
			// REQ-07: a derived requirement and the original one
			#derivation connection {
				end #original ::> SA::Requirements::'Cursor Control';
				end #derive ::> 'Movement Capture';
			}
			// REQ-05: a sub-package organizes the requirements
			package 'Sensor Requirements' {
				requirement <'R2'> Resolution {
					doc /* The mouse shall detect a movement of 0.1 mm */
				}
			}
			// REQ-07: a simple trace between two requirements
			dependency from 'Sensor Requirements'::Resolution to 'Movement Capture';
```

```
				part 'Optical Sensor Unit' : Component {
					// REQ-06: the component satisfies a requirement
					satisfy Requirements::'Movement Capture'.Optical;
				}
```

## Decisions

- Requirements have their own hierarchy, in the `Requirements` package of each engineering perspective (see [STRUCT-09](03-DefaultModelStructure.md#struct-09)).
- Requirements are organized in sub-packages of `Requirements`. Nesting a requirement in another one is not only an organization: in SysML v2 a nested requirement is a sub-requirement, a required constraint of its parent, so the parent is satisfied only if its sub-requirements are. It is used when this is the intent ([REQ-05](#req-05)).
- A derivation connection is strict: whenever the original requirement is satisfied, the derived requirements must be satisfied too. A trace that does not carry this meaning is a `dependency` ([REQ-07](#req-07)).
- A requirement can be linked to any element of an Arcadia model (function, component, exchange, capability…) with a `satisfy`, owned by the satisfying element.
- The `subject` of a requirement is not used for this link: a requirement has a single subject, whereas it can be satisfied by several elements.
- A derivation goes from the derived requirement to the original one, for instance from a logical requirement to the system requirement it derives from.
- The other requirement features of SysML v2 (typing of the `subject`, `concern`, `stakeholder`, `frame`, `actor`, constraints, `verify`) are valid but are not part of the Arcadia concepts: they are not described here.
- The requirements of the Capella Requirements add-on are not translated: an add-on is not native Capella, and requirements are often managed in a dedicated tool. A model that needs them writes them with the native `requirement`.

## Tooling requirements

- Tooling creates requirements in the `Requirements` packages, and shows the requirements satisfied by an element and the elements that satisfy a requirement.

## SysML v2 limitations

- The element named after `by` has to be a feature: a requirement cannot be satisfied `by` a package or a definition. A `satisfy` without `by` written in a definition applies to every usage of the definition (a replicable element relies on it); a package is not itself a satisfying element.
- A `satisfy` owned by a component and designating a requirement nested in another requirement (`satisfy 'Movement Capture'.Optical;`) is reported by the pilot implementation with a warning ("Duplicate of inherited member name 'this' from ownedPerformances, subperformances"). The satisfy usage inherits two redefinitions of `this` from the Kernel Semantic Library: one because it is owned by a part, one because the requirement is nested. The model is valid. There is no warning when the requirement is not nested, or when the `satisfy` is owned by a package.

## Open points

None.

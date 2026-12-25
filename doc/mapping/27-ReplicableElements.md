# Replicable Elements (REC/RPL)

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Scenario](26-Scenario.md) | Next: [EPBS](28-EPBS.md)

## Library definition

None. Reuse is expressed with native SysML v2 definitions and usages: a Replicable Elements Collection (REC) is a set of definitions, a Replica (RPL) is a set of usages typed by them. The default model structure gives them a place ([STRUCT-15](03-DefaultModelStructure.md#struct-15)).

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="rec-01"></a>REC-01 | Replicable Elements Collection (REC) | `re::CatalogElement` (kind `REC`) | Native | a package of `'Replicable Elements'`, named after the REC, with one definition for each root element of the REC (`part def <name> :> Component` or one of its subtypes, `action def <name> :> Function`, and so on) | A set of model elements kept as a pattern, from which replicas are built and kept compliant | P1: a REC is "a definition" and a replica "a use" of it in the Capella documentation; SysML v2 definitions and usages say this natively. P6: the definitions are generic and belong to no perspective |
| <a id="rec-02"></a>REC-02 | Replica (RPL) | `re::CatalogElement` (kind `RPL`, `origin` = its REC) | Native | for each root element of the REC, one usage typed by its definition, placed where the element belongs (a function in the functional breakdown, a component in the structure); the usage of the root bears the name of the replica. The links between the roots of the REC (functions performed by a component, exchanges between root functions, allocations of ports, deployments, realizations between perspectives) are written in each replica, for example `perform action :>> test references Functions::'Root Function'.'Run Network Tests - CMU';` | A use of a REC in a given context | P1. Arcadia keeps functions in the functional breakdown, allocated to components: a usage that would own the functions of the pattern would break this separation |
| <a id="rec-03"></a>REC-03 | Link between a replica element and its REC element | `re::CatalogElementLink` (`target`, `origin`) | Typing | the usage is typed by the definition; an inherited element is designated through the usage (`'Network Adapter - CMU'.p1`) | Keeps each element of a replica attached to the element of the REC it copies | P1: inheritance replaces the copy and its links |
| <a id="rec-04"></a>REC-04 | Elements added or changed in a replica | elements of a replica without link to the REC; values that differ from the REC; `re::CatalogElementLink.unsynchronizedFeatures` | Native | features added in the body of the usage; redefinitions such as `port in1 :>> p1;` or `attribute :>> rate = 250.0;`. A value that a replica changes is given with `default` in the definition | A replica completes or adapts its REC | P1. A value bound with `=` in a definition cannot be redefined (see the SysML v2 limitations) |
| <a id="rec-05"></a>REC-05 | Element of the REC removed from a replica | none: an element of the REC without counterpart in the replica | Not translated – replaced by detaching the replica | none | A replica without an element of its REC | The compliance modes of Capella (REC-07) only allow additions. A replica that must lose an element of its REC is detached: it becomes a copy that is not typed by the definition |
| <a id="rec-06"></a>REC-06 | Suffix of the replica elements | `re::CatalogElement.suffix`, `re::CatalogElementLink.suffixed` | Not translated – replaced by the name of the usage | none | Capella renames each copied element with a suffix to tell the replicas apart | Inherited elements keep the name they have in the REC and are designated through the usage; only the usages of the roots bear names of their own |
| <a id="rec-07"></a>REC-07 | Compliance of a replica (Blackbox, Constrained Reuse, Inheritance, user-defined) | `re::CompliancyDefinition`, `re::CompliancyDefinitionPkg`, `re::CatalogElement.currentCompliancy`, `defaultReplicaCompliancy` | Not translated – out of library scope | none | What a replica may change in its REC | Capella only checks Blackbox. Checking what a replica may change is left to tooling. To be confirmed with TGS ([OP-REC](../ArcadiaLibraryMapping.md#op-rec)) |
| <a id="rec-08"></a>REC-08 | REC that contains replicas of other RECs | a REC whose elements belong to replicas of other RECs | Native | a definition that contains usages of other definitions (`part def Rack :> NodeComponent { part 'Board 1' : 'Network Adapter'; }`) | A composed pattern | P1: the native composition of definitions; the elements of the nested replicas are inherited |
| <a id="rec-09"></a>REC-09 | Catalogs of RECs and RPLs | `re::RecCatalog`, `re::CatalogElementPkg` | Native | `package 'Replicable Elements'` at the root of the model ([STRUCT-15](03-DefaultModelStructure.md#struct-15)); a catalog package becomes a nested package | Where RECs and RPLs are stored | P1. The replicas need no catalog: their usages are in the perspectives |
| <a id="rec-10"></a>REC-10 | Elements outside the REC that it refers to (exchange items, data, interfaces, requirements) | references from the REC elements to elements that are not in the REC | Native | the definition refers to them; every replica shares them, nothing is duplicated | Shared elements | P1. A `satisfy` written in the definition applies to every replica (see the REQ section) |
| <a id="rec-11"></a>REC-11 | Purpose of the REC | `re::CatalogElement.purpose` | Native | `doc` of the package of the REC | Why the REC exists | P1 |
| <a id="rec-12"></a>REC-12 | Other properties of a REC or RPL (author, environment, version, tags, read only) | `re::CatalogElement.author`, `environment`, `version`, `tags`, `readOnly` | Not translated – rarely used | none | Information on the REC | P4: expert judgment, no usage data |
| <a id="rec-13"></a>REC-13 | Replica included in a REC | `re::CatalogElement.kind` = `REC_RPL` | Native | as [REC-08](#rec-08): a usage of the definition of the replicated REC, inside the definition of the composed REC | A replica that a REC includes, to build a composed REC | Capella sets this kind on a replica when a REC includes it |
| <a id="rec-14"></a>REC-14 | Library | `capellamodeller::Library` referenced by a project | Native | a separate model with its own root ([STRUCT-01](03-DefaultModelStructure.md#struct-01)), default structure and replicable elements; the project refers to its elements by qualified name or with `import` | A Capella model shared between several projects, often to host RECs or a common data model | P1. SysML v2 has no project concept in the language: references between models are qualified names |
| <a id="rec-15"></a>REC-15 | Grouping of catalog elements | `re::CatalogElement.kind` = `GROUPING` | Not translated – legacy | none | Not described in the Capella documentation | Capella never sets this kind: it is only read to disable the suffix |

## Example

From [`examples/concepts/replicable-elements.sysml`](../../examples/concepts/replicable-elements.sysml), validated with the SysML v2 pilot implementation.

```
	package 'Replicable Elements' {
		package 'Unit Network Adapter' {
			doc /* Network adapter reused in each unit of the system. */
			action def 'Run Network Tests' :> Function;
			part def 'Network Adapter' :> Component {
				port p1 : ComponentPort;
				port p2 : ComponentPort;
				attribute rate : Real default 100.0;
				perform action test : 'Run Network Tests';
			}
		}
	}
	package <LA> 'Logical Architecture' {
		package Functions {
			action 'Root Function' : Function {
				action 'Run Network Tests - PVDU' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests';
			}
		}
		package Structure {
			part system : Component {
				part 'Network Adapter - PVDU' : 'Replicable Elements'::'Unit Network Adapter'::'Network Adapter' {
					perform action :>> test references Functions::'Root Function'.'Run Network Tests - PVDU';
					port in1 :>> p1;
					attribute :>> rate = 250.0;
					part 'Extra Unit' : Component;
				}
			}
		}
	}
```

## Decisions

- A REC is written with definitions and a replica with usages typed by them ([REC-01](#rec-01), [REC-02](#rec-02)). This was already the intent of the initial contribution ("REC/RPL (Definitions and Usages, tooling)").
- A REC with several roots gives one definition for each root, and each usage stays where the element belongs: functions in the functional breakdown, components in the structure. No element groups the usages of one replica: their types relate them. The links between roots are written again in each replica ([REC-02](#rec-02)).
- The definitions of the RECs are kept in the `'Replicable Elements'` package at the root of the model, one nested package for each REC ([REC-09](#rec-09)). They belong to no perspective (P6), so that a REC can span several perspectives; the realizations between its perspectives are links between roots.
- A change to the content of a REC that its replicas inherit from the definitions applies at once to all its replicas, as SysML v2 inheritance does. The links between the roots of a REC with several roots are written again in each replica ([REC-02](#rec-02)): a link added to the REC is not in the existing replicas until tooling writes it there. In Capella, a replica is a copy updated by an explicit command and may lag behind its REC on purpose. Whether this lag is a real need is a question for TGS ([OP-REC](../ArcadiaLibraryMapping.md#op-rec)); if it is, a new version of a REC can be a new definition that specializes the previous one, each replica being moved to it when decided.
- A replica does not remove an element of its REC ([REC-05](#rec-05)): it is detached instead.
- The compliance modes are not translated ([REC-07](#rec-07)), with a question to TGS: Capella itself only checks Blackbox.
- A Capella library is a separate model, with the full structure of a model ([REC-14](#rec-14)).
- A migration builds the definitions from the elements of each REC, turns the source elements of the REC and each replica into usages typed by them, and writes the differences of each replica as in [REC-04](#rec-04). An element of a REC that is missing in a replica (removed, or added to the REC after the replica was created) is inherited by the replica, and the migration report lists it.
- Generalization and abstract components or capabilities are not translated: they are replaced by REC/RPL (see [COMP-06](05-Component.md#comp-06), [COMP-07](05-Component.md#comp-07), [CAP-11](18-Capability.md#cap-11)).

## Tooling requirements

- Create a REC from a selection: the definitions are created from the selected elements, and the selected elements become usages typed by them.
- Instantiate a REC: one usage for each root of the REC, with the links between roots.
- Detach a replica: replace its usages by untyped copies of the inherited elements.
- Tooling offers no way to remove an inherited element from a replica.
- A library is open in read or read-write mode in a project; a library does not refer to a project.

## SysML v2 limitations

- A value bound with `=` in a definition cannot be redefined in a usage (error "Cannot override a binding feature value" in the pilot implementation): a value that a replica may change is written with `default` in the definition.
- An inherited feature can only be removed with a redefinition of multiplicity `[0]`, which the pilot implementation reports with a warning: hence [REC-05](#rec-05).

## Open points

[OP-REC](../ArcadiaLibraryMapping.md#op-rec) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

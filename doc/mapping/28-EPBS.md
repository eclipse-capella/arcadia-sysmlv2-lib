# EPBS

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Replicable Elements](27-ReplicableElements.md)

The End-Product Breakdown Structure (EPBS) describes the system as it is acquired and produced: a tree of configuration items, each one to acquire, or to design and produce, in as many copies as the Physical Architecture requires. A configuration item groups physical elements that are managed together (a board and its software, a set of cables), or stands for several identical physical elements (two switches of the same reference). The Arcadia method gives the EPBS no functional content and no data or interface model.

## Library definition

```
	part def ConfigurationItem :> Component {
		private doc /* An EPBS configuration item: a part of the system to acquire, or to design and produce, in as many copies
		 * as the Physical Architecture requires, and assembled with other items to make each copy of the system.
		 * The configuration items form the product breakdown: a configuration item contains the usages of its own items,
		 * with their number of copies as multiplicity. The identifier of a configuration item is the short name of its usage.
		 * A configuration item realizes physical components, physical links and physical ports:
		 * 'allocation : Realization allocate <physical element> to self;'. */
		attribute kind : ConfigurationItemKind [0..1];
	}

	enum def ConfigurationItemKind {
		private doc /* The kind of a configuration item. */
		enum SystemCI;
		enum PrimeItemCI;
		enum HWCI;
		enum CSCI;
		enum InterfaceCI;
		enum COTSCI;
		enum NDICI;
	}
```

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="ci-01"></a>CI-01 | Configuration Item | `epbs::ConfigurationItem` (a `cs::Component`), in the configuration item package of the EPBS | Library | `part def ConfigurationItem :> Component`, used as `part <name> : ConfigurationItem` in the `Structure` package of the EPBS; an item used in several places is a `part def <name> :> ConfigurationItem` ([CI-07](#ci-07)) | A part of the system to acquire, or to design and produce, and to assemble with other items | P1: a usage, as the components of the other perspectives (see [COMP-01](05-Component.md#comp-01)). P6: a specialization of the generic `Component` |
| <a id="ci-02"></a>CI-02 | Kind of a configuration item (System, Prime Item, HWCI, CSCI, Interface CI, COTS, NDI) | `epbs::ConfigurationItem.kind` (`epbs::ConfigurationItemKind`) | Library | `attribute kind : ConfigurationItemKind [0..1]`, set as `:>> kind = ConfigurationItemKind::HWCI;`; no value when the kind is `Unset` | What the item is: the system, a grouping item, hardware, software, an interface such as cables, an item bought off the shelf, an item not developed in this breakdown | P3: one attribute rather than seven definitions, as the kind has no other effect. P5: the values of Capella. See [OP-EPBS](../ArcadiaLibraryMapping.md#op-epbs) |
| <a id="ci-03"></a>CI-03 | Identifier of a configuration item | `epbs::ConfigurationItem.itemIdentifier` | Native | the short name of the usage, or of the definition of an item used in several places: `part <'MB-100'> 'Main Board' : ConfigurationItem` | The alphanumeric identifier under which the item is managed, base of the serial numbers of its copies | P1: a short name is the identifier of an element in SysML v2. P3: no library attribute |
| <a id="ci-04"></a>CI-04 | Breakdown of a configuration item | `epbs::ConfigurationItem.ownedConfigurationItems`, with the `cs::Part` of each child item | Native | the usages of the child items, nested in the usage of the parent item | The product tree: a grouping item (Prime Item) contains its items, and the system is at the root | P1, as the subcomponents of a component |
| <a id="ci-05"></a>CI-05 | Number of copies of a configuration item | multiplicity of the `cs::Part` of the item (`ownedMinCard`, `ownedMaxCard`) | Native | the multiplicity of the usage: `part Switch : ConfigurationItem [2]` | An item is listed once in the tree, with the number of copies that each copy of its parent needs | P1. The Arcadia method lists an item once with its number of copies. A number of copies written in a constraint stays a constraint |
| <a id="ci-06"></a>CI-06 | Physical elements realized by a configuration item | `epbs::ConfigurationItem.ownedPhysicalArtifactRealizations` (`epbs::PhysicalArtifactRealization`), towards a `pa::PhysicalComponent`, a `cs::PhysicalLink` or a `cs::PhysicalPort` | Library | `allocation : Realization allocate <physical element> to self;`, one for each realized element | The physical components (Node or Behavior), physical links and physical ports that the item provides | P1, as [REAL-01](15-Realization.md#real-01). An item can realize several elements: this is how it groups them |
| <a id="ci-07"></a>CI-07 | Configuration item used in several places | a `epbs::ConfigurationItem` typed by several `cs::Part` (tool "Reuse Configuration Item" of the EPBS Architecture Blank) | Native | `part def <name> :> ConfigurationItem` in the `Structure` package of the EPBS, with the content of the item (kind, child items, realizations); each Part is a usage typed by it: `part Board : Structure::Board [2];` | One item, described once and used in several grouping items of the tree | P1: definition and usages. P5: the same items and places as in Capella. Capella validates an item with several Parts only in the reusable mode of the project, and reports an error in the default mode; the definition is valid in both A set of several elements reused together is a REC ([REC/RPL](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/85)) |
| <a id="ci-08"></a>CI-08 | Configuration Item Pkg | `epbs::ConfigurationItemPkg` | Native | `package`, see [PKG-09](04-Packages.md#pkg-09) | Organizes the configuration items | P1 |
| <a id="ci-09"></a>CI-09 | Realization of the Physical Architecture by the EPBS | `epbs::PhysicalArchitectureRealization` | Not translated – out of library scope | none | Links the EPBS to the Physical Architecture | As the other realizations between architectures (see the REAL section) |
| <a id="ci-10"></a>CI-10 | Functions, interfaces and data in the EPBS | none: Capella creates no function, interface or data package in the EPBS | Not translated – absent from the method | none; the EPBS of the default structure has only `Capabilities`, `Structure` and `Requirements` ([STRUCT-03](03-DefaultModelStructure.md#struct-03)) | The functional content and the data model stay in the other perspectives | The Arcadia method gives the product breakdown no functional content and no data or interface model |
| <a id="ci-11"></a>CI-11 | Ports, exchanges, allocated functions, modes and states of a configuration item | features inherited from `cs::Component` | Not translated – absent from the method | none | Behavior and interfaces belong to the physical elements that the item realizes | The EPBS describes items to acquire and produce; their behavior and interfaces are those of the realized physical elements |

## Example

From [`examples/concepts/epbs.sysml`](../../examples/concepts/epbs.sysml), validated with the SysML v2 pilot implementation.

```
	package <EPBS> 'EPBS Architecture' {
		metadata ArcadiaPackage { engineeringPerspective = ArcadiaEngineeringPerspective::EPBS; }
		// CI-10: no functions, interfaces or data in the EPBS
		package Capabilities;
		package Structure {
			// CI-07: an item used in several places of the tree is a definition, with its content
			part def Switch :> ConfigurationItem {
				:>> kind = ConfigurationItemKind::COTSCI;
				// CI-06: an item can realize several physical elements. The realizations belong to the item, as in Capella: every usage of the item states that this item provides them
				allocation : Realization allocate PA::Structure::system.'Mouse Body'.'Left Switch' to self;
				allocation : Realization allocate PA::Structure::system.'Mouse Body'.'Right Switch' to self;
			}

			// CI-01, STRUCT-12: the root configuration item; CI-02: its kind
			part system : ConfigurationItem {
				:>> kind = ConfigurationItemKind::SystemCI;
				// CI-06, STRUCT-13: it realizes the root component of the Physical Architecture
				allocation : Realization allocate PA::Structure::system to self;

				// CI-04: a configuration item that groups other items (prime item)
				part 'Electronic Assembly' : ConfigurationItem {
					:>> kind = ConfigurationItemKind::PrimeItemCI;
					// CI-03: the identifier of the configuration item is its short name
					part <'MB-100'> 'Main Board' : ConfigurationItem {
						:>> kind = ConfigurationItemKind::HWCI;
						allocation : Realization allocate PA::Structure::system.'Mouse Body'.'Main Board' to self;
					}
					part <'FW-2'> Firmware : ConfigurationItem {
						:>> kind = ConfigurationItemKind::CSCI;
						allocation : Realization allocate PA::Structure::system.Firmware to self;
					}
					part 'Optical Sensor' : ConfigurationItem {
						:>> kind = ConfigurationItemKind::COTSCI;
						allocation : Realization allocate PA::Structure::system.'Mouse Body'.'Optical Sensor' to self;
					}
					// CI-05: one item for the two switches, with its number of copies; CI-07: a usage of the definition
					part Switch : Structure::Switch [2];
				}
				// CI-07: the same item, used a second time: spare switches delivered with the mouse
				part 'Spare Switches' : Structure::Switch [2];
				part <'HS-10'> Housing : ConfigurationItem {
					:>> kind = ConfigurationItemKind::HWCI;
					allocation : Realization allocate PA::Structure::system.'Mouse Body' to self;
				}
				part 'USB Cable' : ConfigurationItem {
					:>> kind = ConfigurationItemKind::InterfaceCI;
					allocation : Realization allocate PA::Structure::system.'USB Cable' to self;
				}
			}
		}
		package Requirements;
	}
```

## Decisions

- A configuration item is a usage, as the components of the other perspectives: the product tree is a tree of usages, and the number of copies is the multiplicity of the usage ([CI-01](#ci-01), [CI-04](#ci-04), [CI-05](#ci-05)). The method's "an item is listed once, with its number of copies" is the multiplicity.
- An item used in several places of the tree is a definition, and each place a usage typed by it ([CI-07](#ci-07)): this is what Capella does when an item is reused with the "Reuse Configuration Item" tool, which gives the item several Parts. An item used only once stays a usage, as in the other perspectives. A set of several elements reused together is a REC ([REC/RPL](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/85)). An NDI item that only refers by its name to an item described elsewhere is not needed any more: the item is reused instead.
- The kind is one attribute with the values of Capella ([CI-02](#ci-02)). These values mix three aspects (place in the tree: System, Prime Item; nature: hardware, software, interface; acquisition: COTS, NDI), so that a software item bought off the shelf cannot be described with one value: this is a question to TGS ([OP-EPBS](../ArcadiaLibraryMapping.md#op-epbs)).
- The identifier of an item is the short name of its usage, or of its definition when it is used in several places ([CI-03](#ci-03)). The copies actually built, each with its serial number, are not described by the EPBS; a model that needs them can use SysML v2 individuals (`individual part def`), outside the library.
- The EPBS of the default structure has no `Functions`, `Interfaces` and `Data` packages, and its `system` is a `ConfigurationItem` of kind `SystemCI` ([CI-10](#ci-10), [STRUCT-12](03-DefaultModelStructure.md#struct-12)). The `Capabilities` package is kept: Capella creates a capability realization package in the EPBS.
- The realization of physical links and physical ports ([CI-06](#ci-06)) uses the physical port and physical link of the library ([#65](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/issues/65)).

## Tooling requirements

- [CI-01](#ci-01): a configuration item is created in the `Structure` package of the EPBS or in another configuration item, with the kind chosen by the creation tool (as the palette of the Configuration Items Breakdown view).
- [CI-03](#ci-03): the identifier is edited in the properties of the item and stored as the short name of the usage, or of the definition when the item is used in several places ([CI-07](#ci-07)).
- [CI-07](#ci-07): reusing an item that is a usage turns it into a definition, with its content, and the existing usage and the new one are typed by it.
- [CI-06](#ci-06): a configuration item realizes only physical components, physical links and physical ports; tooling checks the kind of the realized element, and reports a leaf item that realizes nothing.
- A transition from the Physical Architecture creates one configuration item for each selected physical component, with the realization, and a kind chosen by the user.

## SysML v2 limitations

- A short name is unique in its namespace only, not in the whole model: the uniqueness of the identifiers of the configuration items is checked by tooling.

## Open points

[OP-EPBS](../ArcadiaLibraryMapping.md#op-epbs) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

# Data model

[Contents](../ArcadiaLibraryMapping.md#contents) | Previous: [Views](21-Views.md)

## Library definition

None. Classes, properties and types are written with standard SysML v2 only: definitions (`item def`, `attribute def`, `enum def`), their features, and the types of the standard library (`ScalarValues`, `Collections`). Any tool can read and evaluate them.

The data model is defined in the `Data` package of an engineering perspective ([STRUCT-07](03-DefaultModelStructure.md#struct-07)) and in its sub-packages ([PKG-04](04-Packages.md#pkg-04)).

## Mapping

| ID | Capella concept | Capella metamodel | Treatment | In SysML v2 | Meaning | Rationale |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="data-01"></a>DATA-01 | Class | `information::Class` with `isPrimitive` false | Native | `item def <name>;` | A structured piece of information that has an identity: two instances with the same values are still two distinct things | P1, P2: an item definition is the standard SysML v2 way to define something that exists and can be transferred or referred to |
| <a id="data-02"></a>DATA-02 | Primitive class | `information::Class.isPrimitive` | Native | `attribute def <name>;` | A structured value with no identity: two instances with the same values are the same value | P1, P2: this is the meaning of an attribute definition (data type) in SysML v2 |
| <a id="data-03"></a>DATA-03 | Property typed by a data type or by a primitive class | `information::Property` (`capellacore::Classifier.ownedFeatures`), `modellingcore::AbstractTypedElement.abstractType` | Native | `attribute <name> : <type> [<multiplicity>];` | A named value of the class | P1 |
| <a id="data-04"></a>DATA-04 | Composition | `information::Property.aggregationKind` = COMPOSITION, typed by a class | Native | `item <name> : <class> [<multiplicity>];` | The class contains instances of another class | P1: a feature is composite unless it is a reference |
| <a id="data-05"></a>DATA-05 | Navigable role of an association or of an aggregation | `information::Property.aggregationKind` = ASSOCIATION or AGGREGATION, typed by a class; `information::Association.navigableMembers` | Native | `ref item <name> : <class> [<multiplicity>];` | The class refers to instances of another class, which it does not contain | P1 |
| <a id="data-06"></a>DATA-06 | Association: its name and its role that is not navigable | `information::Association` (`name`, `ownedMembers`) | Native | In a new model: none, the feature of the class is enough ([DATA-04](#data-04), [DATA-05](#data-05)). A migration can keep the association: `connection def <name> { end <role> [<multiplicity>] item <end1> : <class1> [1]; end item <end2> : <class2> [1] crosses <end1>.<feature>; }` | The relation between two classes, as an element of its own | P1: SysML v2 does not need an association to relate two definitions. P5: the name of the association and the role that is not navigable are kept when a model is migrated |
| <a id="data-07"></a>DATA-07 | Difference between an aggregation and a plain association | `information::Property.aggregationKind` = AGGREGATION | Not translated – replaced by a reference ([DATA-05](#data-05)) | none | A weak form of containment | P1: SysML v2 knows composite features and references only. The Capella documentation advises not to use aggregations unless the project defines their meaning |
| <a id="data-08"></a>DATA-08 | Generalization, abstract class or type | `capellacore::Generalization`, `capellacore::GeneralizableElement.abstract` | Native | `item def <name> :> <general>;`, with several general definitions when needed; `abstract item def <name>;`. The same for `attribute def` and `enum def`. A property or an operation that is abstract: `abstract attribute <name> : <type>;`, `abstract action <name>;` | A class or a type specializes another one | P1 |
| <a id="data-09"></a>DATA-09 | Cardinality and order of a property | `information::MultiplicityElement.ownedMinCard`, `ownedMaxCard`, `ordered` | Native | `[<min>..<max>]`, `ordered` | How many values a property has, and whether their order matters | P1 |
| <a id="data-10"></a>DATA-10 | Uniqueness of the values of a property | `information::MultiplicityElement.unique` | Native | nothing to write: the values of a SysML v2 feature are unique by default; `nonunique` when the same value can appear several times. The "Is Unique" box of Capella, when it is not checked, is not kept by a migration | Whether the same value can appear twice in a property that has several values | P1, P4: in Capella the box is not checked when a property is created, and its documentation states that the default should be "unique". An unchecked box is therefore not a choice of the modeller (see Decisions) |
| <a id="data-11"></a>DATA-11 | Default value, derived property, read-only property | `information::MultiplicityElement.ownedDefaultValue`, `information::Property.isDerived`, `isReadOnly` | Native | `attribute <name> : <type> default <value>;`, `derived attribute ...`, `constant attribute ...` | Usual settings of a property | P1 |
| <a id="data-12"></a>DATA-12 | Visibility | `capellacore::Feature.visibility`, `datatype::DataType.visibility`, `information::Collection.visibility` (`capellacore::VisibilityKind`: PUBLIC, PROTECTED, PRIVATE, PACKAGE) | Native | `private` or `protected` before the property; public is the default. A class or a type that is used in its package only: `private` before its definition. The PACKAGE visibility of a property is not translated: the property stays public | Who can use a property, a class or a type | P1. SysML v2 has no visibility limited to a package for the feature of a definition |
| <a id="data-13"></a>DATA-13 | Numeric type, string type | `datatype::NumericType` (`kind`, `ownedMinValue`, `ownedMaxValue`, `minInclusive`, `maxInclusive`), `datatype::StringType` (`ownedMinLength`, `ownedMaxLength`) | Native | a type of the standard library used directly (`Integer`, `Natural`, `Real`, `String`), or a named type that specializes one of them, with its bounds as constraints: `attribute def <name> :> Natural { assert constraint { that <= 23 } }`, `attribute def <name> :> String { assert constraint { StringFunctions::Length(that) <= 4 } }`. A bound that Capella excludes (`minInclusive` or `maxInclusive` unchecked; both are checked by default on a numeric type) is written with `>` or `<`: `assert constraint { that > 0 and that < 100 }`. An exclusion on a bound that does not exist is ignored (the predefined type UnsignedInteger has `maxInclusive` unchecked and no maximum) | A simple type, with its bounds | P1, P2: the types of the standard library are known by every tool, and the constraints can be evaluated |
| <a id="data-14"></a>DATA-14 | Boolean type | `datatype::BooleanType` (`ownedLiterals`) | Native | `Boolean`. A migration can keep a boolean type with named literals: `enum def <name> :> Boolean { enum <literal1> = true; enum <literal2> = false; }` | A type with two values | P1 |
| <a id="data-15"></a>DATA-15 | Enumeration, value of a literal | `datatype::Enumeration` (`ownedLiterals`, `domainType`), `datavalue::EnumerationLiteral.domainValue` | Native | `enum def <name> { enum <literal>; }`; with values: `enum def <name> :> Natural { enum <literal> = 0; }` | A type defined by the list of its values | P1 |
| <a id="data-16"></a>DATA-16 | "Predefined Types" package | the data package and the types that Capella creates in the `Data` package of a new project (Boolean, Byte, Char, Double, Float, Hexadecimal, Integer, Long, LongLong, Short, String, UnsignedInteger, UnsignedShort, UnsignedLong, UnsignedLongLong) | Not translated – replaced by the SysML v2 standard library | none | Simple types offered by default | P1, P2 (see Decisions for the migration) |
| <a id="data-17"></a>DATA-17 | Collection | `information::Collection` (`kind`, `type`, `index`, `aggregationKind`, cardinalities) | Native | the multiplicity of the property ([DATA-09](#data-09)). A migration can keep a collection of values (a data type or a primitive class) that types several properties: `attribute def <name> :> Collections::List { attribute :>> elements : <type> [<multiplicity>]; }`. A collection of classes is not kept (`List` is an attribute definition, which cannot hold items): each property takes the class, the multiplicity and the order of the collection The index of a collection is not translated | A type that groups several values of the same type | P1: in SysML v2 a feature has several values through its multiplicity. The Capella documentation presents collections as design concepts |
| <a id="data-18"></a>DATA-18 | Union, variant | `information::Union` (`kind`, `discriminant`, `defaultProperty`), `information::UnionProperty` | Not translated – rarely used | none | A class of which only one property has a value at a time, chosen by a discriminant | P4: the Capella documentation presents unions as mainly used in relation with software programming languages. Their real use is to be confirmed ([OP-DATA-USAGE](../ArcadiaLibraryMapping.md#op-data-usage)) |
| <a id="data-19"></a>DATA-19 | Data values: named values, references to a value, expressions | `datavalue::DataValue` and its sub-classes, owned by a data package, a class or a type (`ownedDataValues`) | Native | `attribute <name> : <type> = <expression>;` | A named value, which can be used in other values | P1, P2: the expression can be evaluated |
| <a id="data-20"></a>DATA-20 | Minimum and maximum values, minimum and maximum lengths of a property | `information::MultiplicityElement.ownedMinValue`, `ownedMaxValue`, `minInclusive`, `maxInclusive`, `ownedMinLength`, `ownedMaxLength` | Native | a constraint of the class: `assert constraint { <property> >= <min> and <property> <= <max> }`. A bound that Capella excludes (`minInclusive` or `maxInclusive` unchecked) is written with `>` or `<` | The bounds of a property | P1, P2. Unlike a numeric type, a Capella property has both boxes unchecked when it is created: a modeller who sets a bound without opening the boxes gets an excluded bound (see Decisions) |
| <a id="data-21"></a>DATA-21 | Null value | `information::MultiplicityElement.ownedNullValue`, `datatype::DataType.nullValue` | Native | an optional property: `[0..1]`. The value that codes the absence is not kept | The value that stands for "no value" | P1: in SysML v2 a property that has no value is a property with zero value |
| <a id="data-22"></a>DATA-22 | Pattern | `datatype::DataType.pattern` | Native | `rep pattern language "regex" /* <pattern> */` in the type | The textual pattern that the values of a type follow | P1: a textual representation in another language |
| <a id="data-23"></a>DATA-23 | Operation of a class | `information::Service` (`information::Operation`, with its `ownedParameters`) | Native | `action <name> { in <parameter> : <type>; }` or `calc <name> { in <parameter> : <type>; return : <type> = <expression>; }` in the definition. The direction of a parameter is `in`, `out` or `inout`, and the Return direction is the `return` of a `calc`. The Exception direction, the passing mode, the synchronism and the thrown exceptions are not translated ([DATA-29](#data-29)) | A behavior or a computation offered by the class | P1. The Capella documentation recommends not to use operations in classes, unless there is a specific need |
| <a id="data-24"></a>DATA-24 | Final | `modellingcore::FinalizableElement.final` on a class, a type or a property | Not translated – rarely used | none. Two cases are covered by SysML v2 itself: an enumeration cannot be specialized, and a value bound with `=` cannot be redefined, unlike a value given with `default` | The element cannot be specialized or redefined | P4: found in neither Capella sample model |
| <a id="data-25"></a>DATA-25 | Discrete type | `datatype::DataType.discrete` | Typing | the standard type that the type specializes: `Integer` and `Natural` are discrete, `Real` is not | Whether the values of a type are discrete | P1 |
| <a id="data-26"></a>DATA-26 | Key of a class | `information::Class.keyParts` (`information::KeyPart`), `information::Property.isPartOfKey` | Not translated – rarely used | none | The properties that identify an instance of the class | P4: a database concept. Found in the Capella sample model of an in-flight entertainment system, not in the other one: this is a presumption of rare use, and its real use is to be confirmed ([OP-DATA-USAGE](../ArcadiaLibraryMapping.md#op-data-usage)) |
| <a id="data-27"></a>DATA-27 | Physical quantities and units | `datatype::PhysicalQuantity` (`unit`), `information::Unit`, `datavalue::NumericValue.unit` | Native | a quantity is an attribute definition that specializes a quantity of the standard library: `attribute def Pressure :> ISQ::PressureValue;`, or `ScalarQuantityValue` when no standard quantity fits. The unit is written on the value: `attribute pressure : Pressure default 1013 [hecto*Pa];`, and in the bounds: `assert constraint { that >= 0 [h] and that <= 23 [h] }`. A unit that is not in the standard libraries is declared in the `Data` package: `attribute <fps> 'frame per second' : MeasurementUnit;` | A numeric type that has a unit, and the units | P1, P2: the quantities and units of the standard library are known by the tools that compute and convert. The unit that a physical quantity fixes in Capella is not kept apart: it is read on the values and on the bounds. A numeric type that is not a physical quantity, but whose bounds have a unit, is translated the same way (see Decisions) |
| <a id="data-28"></a>DATA-28 | Realization of a class or of a type | `information::InformationRealization` (`Class.realizedClasses`, `DataType.realizedDataTypes`) | Not translated – rarely used | none | A class or a type realizes one of the previous engineering perspective | P3, P4: a judgment of the authors, to be confirmed ([OP-DATA-REALIZATION](../ArcadiaLibraryMapping.md#op-data-realization)); the IFE sample has 20 such realizations (12 classes, 8 types) and Level Crossing none. The Capella documentation recommends to reference the data of a level above instead of transitioning them to the next level. These definitions do not specialize `ArcadiaElement`, so `Realization` cannot type their allocation, and a plain allocation definition would carry no status and no property value. The realization of an exchange item is translated ([EI-05](16-ExchangeItem.md#ei-05)) |
| <a id="data-29"></a>DATA-29 | Other settings of properties and operations | `capellacore::Feature.isStatic`, `information::Parameter.passingMode`, `information::Service.synchronismKind`, `information::Service.thrownExceptions`, direction EXCEPTION of a parameter | Not translated – rarely used | none | A static property or operation; how a parameter is passed (by value, by reference); whether an operation is synchronous; the exceptions that an operation can raise | P4: found in neither Capella sample model, which have no operation of a class, and the Capella documentation recommends not to use them. SysML v2 has no `static` keyword (checked with the pilot implementation); no equivalent of the other settings was found in the standard library or in the official examples |

## Example

From [`examples/concepts/data-model.sysml`](../../examples/concepts/data-model.sysml), validated with the SysML v2 pilot implementation.

```
	package Data {
		// DATA-13: a numeric type and a string type, with their bounds
		attribute def SeatNumber :> Natural { assert constraint { that >= 1 and that <= 400 } }
		attribute def FlightCode :> String {
			assert constraint { StringFunctions::Length(that) <= 6 }
			// DATA-22: a pattern
			rep pattern language "regex" /* [A-Z]{2}[0-9]{1,4} */
		}
		// DATA-27: quantities and units of the standard libraries
		attribute def Pressure :> PressureValue;
		attribute def Hour :> DurationValue { assert constraint { that >= 0 [h] and that <= 23 [h] } }
		// DATA-27: a unit of the model that is not in the standard libraries
		attribute <fps> 'frame per second' : MeasurementUnit;
		attribute def FrameRate :> ScalarQuantityValue;
		// DATA-15: an enumeration, and an enumeration whose literals have a value
		enum def FlightPhase { enum taxi; enum climb; enum cruise; enum descent; }
		enum def Priority :> Natural { enum low = 0; enum normal = 1; enum high = 2; }

		// DATA-02: a primitive class
		attribute def Position {
			// DATA-03: properties
			attribute latitude : Real;
			attribute longitude : Real;
			// DATA-20: bounds of a property
			assert constraint { latitude >= -90.0 and latitude <= 90.0 }
		}

		// DATA-01, DATA-08: a class, abstract, and a class that specializes it
		abstract item def Media {
			// DATA-11: a read-only property
			constant attribute id : Natural;
			// DATA-08: an abstract property, to be given a value by the specializations
			abstract attribute format : String;
			// DATA-12: visibility
			private attribute storageKey : String;
		}
		item def Movie :> Media {
			// DATA-11: a default value
			attribute title : String default "untitled";
			// DATA-09, DATA-17: multiplicity and order; a collection is a multiplicity
			attribute languages : String [1..*] ordered;
			// DATA-21: a property that may have no value
			attribute rating : Natural [0..1];
			attribute duration : Natural;
			attribute :>> format = "mp4";
			// DATA-11: a derived property
			derived attribute isLong : Boolean = duration > 120;
			// DATA-23: an operation, with the direction of its parameters
			calc remainingTime { in elapsed : Natural; return : Integer = duration - elapsed; }
			action seek { in position : Natural; out accepted : Boolean; }
		}

		// DATA-17: a collection of values that types several properties is kept as a list
		attribute def Languages :> Collections::List {
			attribute :>> elements : String [0..*];
		}

		item def Seat {
			attribute number : SeatNumber;
		}
		item def Cabin {
			// DATA-04: a composition
			item seats : Seat [1..*];
		}
		item def Passenger {
			attribute name : String;
			attribute priority : Priority = Priority::normal;
			// DATA-05: the navigable role of an association
			ref item seat : Seat [0..1];
		}

		// DATA-06: an association kept by a migration, with its name and its role that is not navigable
		connection def Occupies {
			end occupant [0..1] item passenger : Passenger [1];
			end item occupied : Seat [1] crosses passenger.seat;
		}

		// DATA-19: a named value
		attribute maximumSeatNumber : SeatNumber = 400;
```

```
		// EI-03: the keyword of an element follows its type
		item def 'Aircraft Status' :> ExchangeItem {
			attribute position : Position;
			attribute phase : FlightPhase;
			attribute flight : FlightCode;
			// DATA-27: values with their unit
			attribute cabinPressure : Pressure default 1013 [hecto*Pa];
			attribute frameRate : FrameRate default 25 [fps];
		}
		item def 'Play Request' :> ExchangeItem {
			ref item movie : Movie;
			ref item seat : Seat;
```

## Decisions

- **Nothing is added to the library.** In Arcadia a class has a name, named properties, and relations with other classes: composition, specialization and use. Capella implements the data model as a UML class diagram, with additional settings that come from software engineering. Standard SysML v2 covers what the method asks for, and data written this way can be read, checked and computed by other tools (P1, P2). A one-to-one copy of the Capella settings is not sought: the migration yields to P1 and P2.
- **A class is an item definition, a primitive class is an attribute definition** ([DATA-01](#data-01), [DATA-02](#data-02)). The difference is the one that SysML v2 makes: an item has an identity, an attribute value has none. The keyword of a feature follows its type: `attribute` for a data type or a primitive class, `item` for a class that is contained, `ref item` for a class that is referred to. The same rule applies to the elements of an exchange item ([EI-03](16-ExchangeItem.md#ei-03)).
- **An association is not an element in a new model** ([DATA-06](#data-06)). The feature of the class says everything that the method asks for. The `connection def` writing, with an end that `crosses` the feature of the class, follows the association examples of the SysML v2 release; it is meant for migrated models, which keep the name of the association and its role that is not navigable.
- **Uniqueness follows the SysML v2 default** ([DATA-10](#data-10)). In Capella the "Is Unique" box is not checked when a property is created, whereas the Capella documentation states that the default should be "unique". An unchecked box is therefore not read as a choice of the modeller: a migration does not write `nonunique`. A modeller who needs a property that accepts the same value several times writes `nonunique`.
- **Excluded bounds are kept** ([DATA-13](#data-13), [DATA-20](#data-20)). The boxes `minInclusive` and `maxInclusive` say whether a bound belongs to the range, and a constraint with `>` or `<` says the same thing. On a numeric type both boxes are checked by default; on a property both are unchecked by default, so a property whose bounds were set without opening the boxes is migrated with excluded bounds. This is the literal reading of the model. It differs from the Is Unique box ([DATA-10](#data-10)), whose Capella documentation states the default that the modeller should expect.
- **The "Predefined Types" package is not reproduced** ([DATA-16](#data-16)): the types of the SysML v2 standard library are used directly, and the default model structure contains no such package. A migration replaces each predefined type by the nearest standard type, according to its bounds and not to its name: `Natural` for an integer type whose minimum is 0, `Integer`, `Real`, `String`, `Boolean`. A type whose bounds are not expressed by a standard type (in Capella: Byte, from 0 to 255; Char, a string of length 1; Hexadecimal) is kept as a named type with its constraint ([DATA-13](#data-13)).
- **A collection is a multiplicity** ([DATA-17](#data-17)). A named collection type is only kept by a migration, when it is a collection of values that types several properties; a collection of classes is written as the multiplicity of each property, because a list of items cannot be an attribute definition.
- Not translated, with their real use to be confirmed ([OP-DATA-USAGE](../ArcadiaLibraryMapping.md#op-data-usage)): unions and variants ([DATA-18](#data-18)), keys ([DATA-26](#data-26)), and the referenced properties of an exchange item element ([EI-09](16-ExchangeItem.md#ei-09)).
- Not translated, little used: final ([DATA-24](#data-24)) and the other settings of properties and operations ([DATA-29](#data-29)). The migration reports nothing for them. The Capella documentation recommends not to use operations in classes.
- **Quantities and units follow the SysML v2 standard libraries** ([DATA-27](#data-27)). A new model uses the quantities of `ISQ` and the units of `SI` and `USCustomaryUnits`, and writes the unit on the value and in the bounds. Capella has no standard here: a unit is a name typed by the modeller ("Km/h", "HPa", "Hr", "Mn"), without dimension, and a physical quantity is tied to one unit. A numeric type with bounds in a unit is a quantity even when it is not a physical quantity in Capella.
- **A migration converts a unit only when its name is exactly the symbol or the name of a unit of the standard libraries, with the same case.** It does not guess: a change of case can change the unit (`mN` and `MN`, `mPa` and `MPa`). Any other unit is kept as it is, declared as a `MeasurementUnit` in the `Data` package, and the type that uses it is a `ScalarQuantityValue`. The unit of a physical quantity that has no value and no bound is written in the `doc` of the quantity. The conversion of the units that are kept to standard units (for example "Hr" to `h`) is left to the modeller, or to a tool that suggests it.
- **The migration report lists each unit that has no match** (name, types and values that use it), so that the modeller can review them.
- **The realization of classes and types is not translated** ([DATA-28](#data-28)): a class, a primitive class, a type or an enumeration is a plain item, attribute or enumeration definition, and the realization of an exchange item is translated ([EI-05](16-ExchangeItem.md#ei-05)). The migration report lists each realization that it does not keep (realizing and realized elements), so that nothing is lost silently ([OP-DATA-REALIZATION](../ArcadiaLibraryMapping.md#op-data-realization)).

## Tooling requirements

- Tooling shows classes, types and their relations in data diagrams. A composition and a reference are drawn between the two definitions from the feature alone; an association kept by a migration ([DATA-06](#data-06)) gives its name to the link.
- [DATA-16](#data-16): tooling offers the types of the standard library where a type is chosen.
- [DATA-13](#data-13), [DATA-20](#data-20): bounds are written as constraints; tooling can offer a simpler way to enter them.
- [DATA-27](#data-27): tooling offers the quantities and the units of the standard libraries where a type or a value is entered. A unit of another quantity is not detected by the SysML v2 pilot implementation (`5 [m]` is accepted for a pressure): tooling can check the dimension.

## SysML v2 limitations

- No visibility limited to a package for the feature of a definition ([DATA-12](#data-12)).
- A class cannot be declared final ([DATA-24](#data-24)).

## Open points

[OP-DATA-REALIZATION](../ArcadiaLibraryMapping.md#op-data-realization), [OP-DATA-USAGE](../ArcadiaLibraryMapping.md#op-data-usage), [OP-DATA-UNITS](../ArcadiaLibraryMapping.md#op-data-units) (see the [open points register](../ArcadiaLibraryMapping.md#open-points-register)).

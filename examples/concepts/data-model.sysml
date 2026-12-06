/*
 * Copyright (c) 2026 OBEO
 * This program and the accompanying materials
 * are made available under the terms of the Eclipse Public License v2.0
 * which accompanies this distribution, and is available at
 * https://www.eclipse.org/legal/epl-2.0/
 *
 * SPDX-License-Identifier: EPL-2.0
 *
 * Contributors:
 *     Obeo - mapping example for the data model
 */
package DataModelConceptExample {
	private import Arcadia::*;
	private import ScalarValues::*;
	private import ISQ::*;
	private import SI::*;
	private import MeasurementReferences::*;
	private import Quantities::*;

	package Data {
		// DATA-13: a numeric type and a string type, with their bounds
		attribute def SeatNumber :> Natural { assert constraint { that >= 1 and that <= 400 } }
		// DATA-13: a bound that Capella excludes (minInclusive or maxInclusive unchecked)
		attribute def Percentage :> Real { assert constraint { that > 0.0 and that < 100.0 } }
		// DATA-13: a bound that is an expression
		attribute def Counter :> Natural { assert constraint { that <= (2 ** 64) - 1 } }
		// DATA-08: a type that specializes another type
		attribute def 'Exit Row Number' :> SeatNumber;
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
		// DATA-14: a boolean type with named literals
		enum def Answer :> Boolean { enum yes = true; enum no = false; }

		// DATA-02: a primitive class
		attribute def Position {
			// DATA-03: properties
			attribute latitude : Real;
			attribute longitude : Real;
			// DATA-20: bounds of a property
			assert constraint { latitude >= -90.0 and latitude <= 90.0 }
			// DATA-20: a minimum that Capella excludes (minInclusive unchecked)
			assert constraint { longitude > -180.0 and longitude <= 180.0 }
		}

		// DATA-01, DATA-08: a class, abstract, and a class that specializes it
		abstract item def Media {
			// DATA-11: a read-only property
			constant attribute id : Natural;
			// DATA-08: an abstract property, to be given a value by the specializations
			abstract attribute format : String;
			// DATA-12: visibility
			private attribute storageKey : String;
			protected attribute checksum : Natural;
		}
		item def Movie :> Media {
			// DATA-11: a default value
			attribute title : String default "untitled";
			// DATA-09, DATA-17: multiplicity and order; a collection is a multiplicity
			attribute languages : String [1..*] ordered;
			// DATA-21: a property that may have no value; the value that codes the absence in Capella is kept in the doc
			attribute rating : Natural [0..1] {
				doc /* Null value: 0 */
			}
			// DATA-10: the same value can appear several times
			attribute awards : String [0..*] nonunique;
			// DATA-20: the bounds of a property with several values hold for each value
			attribute scores : Natural [0..*];
			assert constraint { scores->ControlFunctions::forAll { in v; v >= 0 and v <= 100 } }
			// DATA-20: the bound of a property that may have no value holds for its value, when there is one
			assert constraint { rating->ControlFunctions::forAll { in v; v <= 10 } }
			attribute duration : Natural;
			attribute :>> format = "mp4";
			// DATA-11: a derived property
			derived attribute isLong : Boolean = duration > 120;
			// DATA-19: unary operators (NOT, POS, SUC, PRE)
			derived attribute isShort : Boolean = not isLong;
			derived attribute sameDuration : Integer = +duration;
			derived attribute nextDuration : Integer = duration + 1;
			derived attribute previousDuration : Integer = duration - 1;
			// DATA-23: an operation, with the direction of its parameters
			calc remainingTime { in elapsed : Natural; return remaining : Integer = duration - elapsed; }
			action seek { in position : Natural; out accepted : Boolean; inout attempts : Natural; }
		}

		// DATA-02: a primitive class with several values of another primitive class
		attribute def Route {
			attribute code : FlightCode;
			attribute waypoints : Position [0..*] ordered;
		}

		// DATA-17: a collection of values that types several properties is kept as a list
		attribute def Languages :> Collections::List {
			attribute :>> elements : String [0..*] ordered nonunique;
		}

		item def Seat {
			attribute number : SeatNumber;
		}
		// DATA-08: a class that specializes several classes
		item def Reservable;
		item def 'Premium Seat' :> Seat, Reservable;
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

		// DATA-06: a kept association, with its name and its role that is not navigable
		connection def Occupies {
			end occupant [0..1] item passenger : Passenger [1];
			end item occupied : Seat [1] crosses passenger.seat;
		}

		// DATA-19: a named value
		attribute maximumSeatNumber : SeatNumber = 400;
	}

	package Interfaces {
		private import Data::*;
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
		}
	}

	package Structure {
		private import Data::*;
		// DATA-32: properties of a component
		part 'Seat Display' : Component {
			attribute brightness : Percentage default 80.0;
			// DATA-32: a default value of a primitive class
			attribute 'Home Position' : Position {
				:>> latitude default 43.6;
				:>> longitude default 1.4;
			}
			// DATA-32: several values of a primitive class, each one named
			attribute route : Route {
				:>> code default "AF7510";
				attribute toulouse : Position { :>> latitude = 43.6; :>> longitude = 1.4; }
				attribute paris : Position { :>> latitude = 48.9; :>> longitude = 2.4; }
				:>> waypoints default (toulouse, paris);
			}
			// DATA-32: a property typed by a class that is not primitive
			ref item seat : Seat [0..1];
		}
	}
}

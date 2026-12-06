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
}

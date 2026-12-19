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
 *     Obeo - component ports and interfaces example
 */
package InterfaceConceptExample {
	private import Arcadia::*;

	package Data {
		item def 'Raw Optical Data X' :> ExchangeItem;
		item def 'Raw Optical Data Y' :> ExchangeItem;
		item def 'Sensor Command' :> ExchangeItem;
	}

	package Interfaces {
		private import Data::*;
		// IF-01: an interface; IF-02: its exchange items, one typed subset for each
		item 'Optical Data' : Interface {
			ref item :> exchangeItems : 'Raw Optical Data X' [0..*];
			ref item :> exchangeItems : 'Raw Optical Data Y' [0..*];
		}
		item 'Sensor Control' : Interface {
			ref item :> exchangeItems : 'Sensor Command' [0..*];
		}
	}

	package Structure {
		private import Data::*;
		private import Interfaces::*;
		part system : Component {
			part 'Optical Sensor Unit' : Component {
				port 'Cable Connector' : ComponentPort {
					out item rawOpticalDataX : 'Raw Optical Data X' [0..*];
					out item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
					in item sensorCommand : 'Sensor Command' [0..*];
					// CP-06: the port provides an interface and requires another one
					ref item :>> providedInterfaces = ('Optical Data');
					ref item :>> requiredInterfaces = ('Sensor Control');
				}
			}
			part 'Mouse Controller' : Component {
				port 'Cable Connector' : ComponentPort {
					in item rawOpticalDataX : 'Raw Optical Data X' [0..*];
					in item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
					out item sensorCommand : 'Sensor Command' [0..*];
					// CP-06: the same interfaces, with the opposite roles
					ref item :>> requiredInterfaces = ('Optical Data');
					ref item :>> providedInterfaces = ('Sensor Control');
				}
			}
			// CE-04: a component exchange conveys exchange items in both directions
			interface cable : ComponentExchange
				connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
				flow of 'Raw Optical Data X' from cp1.rawOpticalDataX to cp2.rawOpticalDataX;
				flow of 'Raw Optical Data Y' from cp1.rawOpticalDataY to cp2.rawOpticalDataY;
				flow of 'Sensor Command' from cp2.sensorCommand to cp1.sensorCommand;
			}
		}
	}
}

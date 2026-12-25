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
 *     Obeo - mapping example for ExchangeItem
 */
package ExchangeItemConceptExample {
	private import Arcadia::*;
	package Data {
		// types of the elements of the exchange items below
		item def Position;
		item def Seat;
		item def Request;
	}

	package Interfaces {
		private import Data::*;
		// EI-01: an exchange item
		item def 'Raw Optical Data' :> ExchangeItem;

		item def 'Status Report' :> ExchangeItem {
			// EI-03: the elements of an exchange item, with their type and their multiplicity
			item position : Position;
			item previousPositions : Position [0..*];
			// EI-06: an element that the exchange item does not contain
			ref item seat : Seat;
		}

		item def 'Position Request' :> ExchangeItem {
			// EI-07: the direction of an element
			in item request : Request;
			out item answer : Position;
			inout item context : Position;
		}

		// EI-05: an exchange item realizes the exchange items of the previous engineering perspective:
		// an allocation definition without name, written in the realizing exchange item
		item def 'Optical Sample' :> ExchangeItem {
			allocation def :> Realization {
				end realized : 'Raw Optical Data';
				end realizing : 'Optical Sample';
			}
			// an exchange item can realize several exchange items
			allocation def :> Realization {
				end realized : 'Status Report';
				end realizing : 'Optical Sample';
			}
		}
	}

	package Functions {
		private import Interfaces::*;
		action 'Root Function' : Function {
			action 'Track Position' : Function {
				out 'FOP 1' : 'Status Report';
				in 'FIP 2' : 'Position Request';
			}
			action 'Display Position' : Function {
				in 'FIP 3' : 'Status Report';
				out 'FOP 4' : 'Position Request';
			}
			// EI-02: the exchange mechanism, stated by the functional exchange
			flow 'Position Report' : FunctionalExchange, EventMechanism
				from 'Track Position'.'FOP 1' to 'Display Position'.'FIP 3' {
				ref item :>> payload : 'Status Report' [*];
			}
			flow 'Position Query' : FunctionalExchange, OperationMechanism
				from 'Display Position'.'FOP 4' to 'Track Position'.'FIP 2' {
				ref item :>> payload : 'Position Request' [*];
			}
		}
	}

	package Structure {
		private import Interfaces::*;
		part system : Component {
			part 'Tracking Unit' : Component {
				port 'Data Link' : ComponentPort {
					out item statusReport : 'Status Report' [0..*];
				}
			}
			part 'Display Unit' : Component {
				port 'Data Link' : ComponentPort {
					in item statusReport : 'Status Report' [0..*];
				}
			}
			interface link : ComponentExchange
				connect 'Tracking Unit'.'Data Link' to 'Display Unit'.'Data Link' {
				// EI-02: the exchange mechanism, stated by a flow of the component exchange
				flow : EventMechanism of 'Status Report' from cp1.statusReport to cp2.statusReport;
			}
		}
	}
}

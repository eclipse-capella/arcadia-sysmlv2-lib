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
 *     Obeo - mapping example for exchanges
 */
package ExchangesConceptExample {
	private import Arcadia::*;

	package Interfaces {
		item def 'Raw Optical Data X' :> ExchangeItem;
		item def 'Raw Optical Data Y' :> ExchangeItem;
		item def 'Motion Vector' :> ExchangeItem;
	}

	package Functions {
		private import Interfaces::*;
		action 'Root Function' : Function {
			action 'Capture Movement' : Function {
				// FPORT-04: a function port that carries several exchange items
				out 'FOP 1' [0..*] : ExchangeItem;
				ref item :> 'FOP 1' : 'Raw Optical Data X' [0..*];
				ref item :> 'FOP 1' : 'Raw Optical Data Y' [0..*];
			}
			action 'Transform Raw Optical Data' : Function {
				in 'FIP 2' [0..*] : ExchangeItem;
				ref item :> 'FIP 2' : 'Raw Optical Data X' [0..*];
				ref item :> 'FIP 2' : 'Raw Optical Data Y' [0..*];
				out 'FOP 3' : 'Motion Vector';
			}
			action 'Update Pointer Position' : Function {
				in 'FIP 4' : 'Motion Vector';
			}
			// FE-01: a functional exchange between two function ports (FE-03, FE-04)
			// FE-02: the exchange item it carries
			flow 'Motion Data' : FunctionalExchange
				from 'Transform Raw Optical Data'.'FOP 3' to 'Update Pointer Position'.'FIP 4' {
				ref item :>> payload : 'Motion Vector' [*];
			}
			// FE-06: a functional exchange that carries several exchange items
			flow 'Optical Data' : FunctionalExchange
				from 'Capture Movement'.'FOP 1' to 'Transform Raw Optical Data'.'FIP 2' {
				ref item :> payload : 'Raw Optical Data X' [0..*];
				ref item :> payload : 'Raw Optical Data Y' [0..*];
			}
		}
		// FE-05: an exchange category is a named annotation that lists the functional exchanges it groups
		metadata 'Optical Data Flows' : ExchangeCategory about 'Root Function'::'Optical Data' {
			// ELEM-03: the description of the category
			doc description /* The exchanges that carry optical data. */
		}
	}

	package Structure {
		private import Functions::*;
		private import Interfaces::*;
		part system : Component {
			part 'Optical Sensor Unit' : Component {
				// CP-01: a component port
				port 'Cable Connector' : ComponentPort {
					// CP-02: an output port; CP-03: one directed feature for each exchange item that goes through the port
					out item rawOpticalDataX : 'Raw Optical Data X' [0..*];
					out item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
				}
				part 'Image Sensor' : Component {
					perform 'Root Function'.'Capture Movement';
					port 'Sensor Output' : ComponentPort {
						out item rawOpticalDataX : 'Raw Optical Data X' [0..*];
						out item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
					}
					// CP-04: a function port of a performed function is allocated to the component port; the allocation is owned by the component
					allocation : FunctionPortAllocation allocate 'Capture Movement'.'FOP 1' to 'Sensor Output';
				}
				// CE-08: the port of the component is delegated to a port of its sub-component, exchange item by exchange item
				bind 'Cable Connector'.rawOpticalDataX = 'Image Sensor'.'Sensor Output'.rawOpticalDataX;
				bind 'Cable Connector'.rawOpticalDataY = 'Image Sensor'.'Sensor Output'.rawOpticalDataY;
			}
			part 'Mouse Controller' : Component {
				perform 'Root Function'.'Transform Raw Optical Data';
				// CP-02: an input port
				port 'Cable Connector' : ComponentPort {
					in item rawOpticalDataX : 'Raw Optical Data X' [0..*];
					in item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
					:>> portDirection = FeatureDirectionKind::'in';
					ref item :>> allocatedFunctionPorts = ('Root Function'.'Transform Raw Optical Data'.'FIP 2');
				}
				port 'Motion Output' : ComponentPort {
                    out item motionVector : 'Motion Vector' [0..*];
                    :>> portDirection = FeatureDirectionKind::'out';
                }
				allocation : FunctionPortAllocation allocate 'Transform Raw Optical Data'.FIP2 to 'Cable Connector';
				// CP-02: an output port that carries no exchange item yet
				port 'Status Output' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
				// CP-02: a bidirectional port
				port 'Debug Link' : ComponentPort {
					in [0..*] : ExchangeItem;
					out [0..*] : ExchangeItem;
				}
				// CP-02: a bidirectional port whose only exchange item goes out keeps the generic feature of the other direction
				port 'Service Link' : ComponentPort {
					out item motionVector : 'Motion Vector' [0..*];
					in [0..*] : ExchangeItem;
				}
				part 'Status Monitor' : Component {
					port 'Status Output' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
				}
				// CE-08: a delegation between two ports that carry no exchange item yet
				bind 'Status Output' = 'Status Monitor'.'Status Output';
			}
			part 'Pointer Driver' : Component {
				perform 'Root Function'.'Update Pointer Position';
				port 'Motion Input' : ComponentPort {
					in item motionVector : 'Motion Vector' [0..*];
					:>> portDirection = FeatureDirectionKind::'in';
				}
			}
			// CE-01: a component exchange between two component ports (CE-02, CE-03)
			interface cable : ComponentExchange
				connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
				// CE-04: exchange items conveyed by the component exchange: one flow for each exchange item
				flow of 'Raw Optical Data X' from cp1.rawOpticalDataX to cp2.rawOpticalDataX;
				flow of 'Raw Optical Data Y' from cp1.rawOpticalDataY to cp2.rawOpticalDataY;
				// EA-01: the functional exchange allocated to the component exchange
				allocation : ExchangeAllocation allocate 'Root Function'.'Optical Data' to self;
			}
			// EA-01: the motion data go from the controller to the driver, which perform the source and the target functions
			interface usb : ComponentExchange
				connect 'Mouse Controller'.'Motion Output' to 'Pointer Driver'.'Motion Input' {
				flow of 'Motion Vector' from cp1.motionVector to cp2.motionVector;
				// EA-01: an exchange that declares its exchange item with "of" (FE-02) is allocated in the same way; the pilot implementation
				// reports a known warning on it (see ci/known-warnings.txt)
				allocation : ExchangeAllocation allocate 'Root Function'.'Motion Data' to self;
			}
		}
		// CE-07: the same definition groups component exchanges
		metadata 'Cables' : ExchangeCategory about system::cable;
	}
}

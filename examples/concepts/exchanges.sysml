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
	private import KerML::FeatureDirectionKind;

	package Data {
		item def 'Raw Optical Data X' :> ExchangeItem;
		item def 'Raw Optical Data Y' :> ExchangeItem;
		item def 'Motion Vector' :> ExchangeItem;
	}

	package Functions {
		private import Data::*;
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
			flow 'Motion Data' : FunctionalExchange of 'Motion Vector'
				from 'Transform Raw Optical Data'.'FOP 3' to 'Update Pointer Position'.'FIP 4';
			// FE-06: a functional exchange that carries several exchange items
			flow 'Optical Data' : FunctionalExchange
				from 'Capture Movement'.'FOP 1' to 'Transform Raw Optical Data'.'FIP 2' {
				ref item :> payload : 'Raw Optical Data X' [0..*];
				ref item :> payload : 'Raw Optical Data Y' [0..*];
			}
		}
	}

	package Structure {
		private import Functions::*;
		private import Data::*;
		part system : Component {
			part 'Optical Sensor Unit' : Component {
				perform 'Root Function'.'Capture Movement';
				// CP-01: a component port
				port 'Cable Connector' : ComponentPort {
					// CP-03: one directed feature for each exchange item that goes through the port
					out item rawOpticalDataX : 'Raw Optical Data X' [0..*];
					out item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
					// CP-02: direction of the port
					:>> portDirection = FeatureDirectionKind::'out';
					// CP-04: function ports allocated to the component port
					ref item :>> allocatedFunctionPorts = ('Root Function'.'Capture Movement'.'FOP 1');
				}
			}
			part 'Mouse Controller' : Component {
				perform 'Root Function'.'Transform Raw Optical Data';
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
	}
}

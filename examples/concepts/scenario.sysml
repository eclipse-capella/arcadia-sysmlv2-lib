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
 *     Obeo - mapping example for Scenario
 */
package ScenarioConceptExample {
	private import Arcadia::*;
	private import ScalarValues::Boolean;

	package Data {
		item def 'Raw Optical Data' :> ExchangeItem;
		item def 'Motion Vector' :> ExchangeItem;
		item def 'Sensor Command' :> ExchangeItem;
	}

	package Interfaces {
		private import Data::*;
		item 'Sensor Control' : Interface {
			ref item :> exchangeItems : 'Sensor Command' [0..*];
		}
	}

	package Functions {
		private import Data::*;
		action 'Root Function' : Function {
			action 'Capture Movement' : Function {
				out 'FOP 1' : 'Raw Optical Data';
			}
			action 'Transform Raw Optical Data' : Function {
				in 'FIP 2' : 'Raw Optical Data';
				out 'FOP 3' : 'Motion Vector';
			}
			action 'Update Pointer Position' : Function {
				in 'FIP 4' : 'Motion Vector';
			}
			flow 'Optical Data' : FunctionalExchange
				from 'Capture Movement'.'FOP 1' to 'Transform Raw Optical Data'.'FIP 2' {
				ref item :>> payload : 'Raw Optical Data' [*];
			}
			flow 'Motion Data' : FunctionalExchange
				from 'Transform Raw Optical Data'.'FOP 3' to 'Update Pointer Position'.'FIP 4' {
				ref item :>> payload : 'Motion Vector' [*];
			}
		}
	}

	package Structure {
		private import Data::*;
		private import Functions::*;
		private import Interfaces::*;
		part system : Component {
			part 'Optical Sensor Unit' : Component {
				perform 'Root Function'.'Capture Movement';
				port 'Cable Connector' : ComponentPort {
					out item rawOpticalData : 'Raw Optical Data' [0..*];
					in item sensorCommand : 'Sensor Command' [0..*];
					ref item :>> requiredInterfaces = ('Sensor Control');
				}
			}
			part 'Mouse Controller' : Component {
				perform 'Root Function'.'Transform Raw Optical Data';
				perform 'Root Function'.'Update Pointer Position';
				port 'Cable Connector' : ComponentPort {
					in item rawOpticalData : 'Raw Optical Data' [0..*];
					out item sensorCommand : 'Sensor Command' [0..*];
					ref item :>> providedInterfaces = ('Sensor Control');
				}
				#modes exhibit state 'Operating Modes' [1] {
					transition first start then idle;
					state idle;
					state tracking;
				}
			}
			interface cable : ComponentExchange
				connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
				flow of 'Raw Optical Data' from cp1.rawOpticalData to cp2.rawOpticalData;
				flow of 'Sensor Command' from cp2.sensorCommand to cp1.sensorCommand;
			}
		}
	}

	package Capabilities {
		private import Data::*;
		private import Functions::*;
		private import Structure::*;

		// A capability of the previous engineering perspective, with the scenario that is realized below
		occurrence 'Track Movement (need)' : Capability {
			action 'Read movement' : Scenario;
		}

		occurrence 'Track Movement' : Capability {

			// SC-01: a scenario, owned by its capability (CAP-08)
			// A scenario of functional exchanges between components
			action 'Read movement' : Scenario {
				// SC-17: the scenario realizes a scenario of the previous engineering perspective
				allocation : Realization allocate 'Track Movement (need)'.'Read movement' to self;
				attribute isMoving : Boolean;

				// SC-02: a lifeline of a component: a reference to the component
				ref part 'Optical Sensor Unit' :> system.'Optical Sensor Unit';
				ref part 'Mouse Controller' :> system.'Mouse Controller' {
					// SC-04: a function displayed on the lifeline, and a second execution of the same function
					perform action :>> 'Transform Raw Optical Data';
					perform action 'Transform Raw Optical Data 2' :> 'Transform Raw Optical Data';
					// SC-15: a mode displayed on the lifeline
					exhibit state tracking references 'Operating Modes'.tracking;
				}

				// SC-05: a message that carries a functional exchange: a flow that specializes the exchange,
				// between the function ports reached through the lifelines
				// SC-15: the message follows the mode on the time axis, so it happens during the mode
				flow 'Optical Data' :> 'Root Function'.'Optical Data', 'Mouse Controller'.tracking.timeEnclosedOccurrences
					from 'Optical Sensor Unit'.'Capture Movement'.'FOP 1' to 'Mouse Controller'.'Transform Raw Optical Data'.'FIP 2' {
					// SC-19: exchange context
					assert constraint 'exchange context' { isMoving }
				}
				// SC-05: the same exchange a second time
				flow 'Optical Data 2' :> 'Root Function'.'Optical Data'
					from 'Optical Sensor Unit'.'Capture Movement'.'FOP 1' to 'Mouse Controller'.'Transform Raw Optical Data 2'.'FIP 2';
				flow 'Motion Data' :> 'Root Function'.'Motion Data'
					from 'Mouse Controller'.'Transform Raw Optical Data'.'FOP 3' to 'Mouse Controller'.'Update Pointer Position'.'FIP 4';

				// SC-09: one total order: a succession from each element of the time axis to the next one
				succession first 'Optical Data' then 'Mouse Controller'.'Transform Raw Optical Data';
				succession first 'Mouse Controller'.'Transform Raw Optical Data' then 'ALT 1';
				// SC-10, SC-12: an ALT fragment, with a guard on its first operand
				decide 'ALT 1';
					if isMoving then 'Motion Data';
					else 'ALT 1 end';
				succession first 'Motion Data' then 'ALT 1 end';
				merge 'ALT 1 end';
				succession first 'ALT 1 end' then 'Optical Data 2';
				succession first 'Optical Data 2' then 'Mouse Controller'.'Transform Raw Optical Data 2';
				succession first 'Mouse Controller'.'Transform Raw Optical Data 2' then 'Control sensor';
				// SC-14: a reference to another scenario
				perform action 'Control sensor' references 'Control sensor';

				// SC-21: the diagram of the scenario
				view '[ES] Read movement' : ES {
					expose 'Optical Sensor Unit';
					expose 'Mouse Controller';
				}
			}

			// A scenario of functions
			action 'Read movement (functions)' : Scenario {
				// SC-03: a lifeline of a function: a reference to the function
				perform action 'Capture Movement' references 'Root Function'.'Capture Movement';
				perform action 'Transform Raw Optical Data' references 'Root Function'.'Transform Raw Optical Data';
				// SC-16: a mode displayed on a lifeline of a function is written on the component that owns the mode
				ref part 'Mouse Controller' :> system.'Mouse Controller' {
					exhibit state tracking references 'Operating Modes'.tracking;
				}
				// the message follows the mode on the time axis, so it happens during the mode
				flow 'Optical Data' :> 'Root Function'.'Optical Data', 'Mouse Controller'.tracking.timeEnclosedOccurrences
					from 'Capture Movement'.'FOP 1' to 'Transform Raw Optical Data'.'FIP 2';
				// SC-11: a PAR fragment
				succession first 'Optical Data' then 'PAR 1';
				fork 'PAR 1';
					then 'Capture Movement';
					then 'Transform Raw Optical Data';
				succession first 'Capture Movement' then 'PAR 1 end';
				succession first 'Transform Raw Optical Data' then 'PAR 1 end';
				join 'PAR 1 end';
			}

			// A scenario of interfaces
			action 'Control sensor' : Scenario {
				ref part 'Optical Sensor Unit' :> system.'Optical Sensor Unit' {
					event occurrence 'Sensor Command received';
					event occurrence 'Sensor Command return sent';
				}
				ref part 'Mouse Controller' :> system.'Mouse Controller' {
					event occurrence 'Sensor Command sent';
					event occurrence 'Sensor Command return received';
				}
				// SC-06: a message that carries an exchange item of an interface
				message 'Sensor Command' of 'Sensor Command'
					from 'Mouse Controller'.'Sensor Command sent' to 'Optical Sensor Unit'.'Sensor Command received';
				// SC-08: the return of the message
				message 'Sensor Command return' of 'Sensor Command'
					from 'Optical Sensor Unit'.'Sensor Command return sent' to 'Mouse Controller'.'Sensor Command return received';
				succession first 'Sensor Command' then 'LOOP 1';
				// SC-11: a LOOP fragment
				merge 'LOOP 1';
					then 'Sensor Command return';
				succession first 'Sensor Command return' then 'LOOP 1 end';
				decide 'LOOP 1 end';
					then 'LOOP 1';
					then done;
			}

			// A scenario of behavioral exchanges between components
			action 'Use cable' : Scenario {
				ref part 'Optical Sensor Unit' :> system.'Optical Sensor Unit';
				ref part 'Mouse Controller' :> system.'Mouse Controller';
				// SC-07: a message that carries a component exchange: a connection that specializes the exchange,
				// with the flow of the exchange item that the message states, named as the feature of the port
				interface cable :> system.cable
					connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
					flow rawOpticalData of 'Raw Optical Data' from cp1.rawOpticalData to cp2.rawOpticalData;
				}
				interface 'cable 2' :> system.cable
					connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
					flow sensorCommand of 'Sensor Command' from cp2.sensorCommand to cp1.sensorCommand;
				}
				// SC-07: a message that states no exchange item has no flow
				interface 'cable 3' :> system.cable
					connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector';
				// SC-09: the order is written between the flows; a message without flow is ordered as a connection
				succession first cable.rawOpticalData then 'cable 2'.sensorCommand;
				succession first 'cable 2'.sensorCommand then 'cable 3';
			}
		}
	}
}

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
 *     Obeo and Thales Global Services - initial implementation
 *     Obeo - example evolutions since the initial implementation
 */
occurrence def <SE> OpticalMouseModel {
	metadata ArcadiaPackage {engineeringPerspective = ArcadiaEngineeringPerspective::SystemEngineering;}
    private import Arcadia::*;
	private import ScalarValues::Integer;
	private import ScalarValues::Boolean;
	private import SI::kg;
	private import SI::W;
	private import ModelingMetadata::*;
	private import RequirementDerivation::*;

	package <OA> 'Operational Analysis' {
		metadata ArcadiaPackage {engineeringPerspective = ArcadiaEngineeringPerspective::OperationalAnalysis;}
		doc /* Defines the operational view of the system context and stakeholder needs.
		Captures missions, actors, and activities without technical constraints.
		Serves as the foundation for deriving system-level requirements. */
		package Functions {
			private import Data::*;
			action 'Root Activity' : Function;
		}
		package Capabilities;
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
		}
		package Requirements;
	}

	package <SA> 'System Analysis' {
		metadata ArcadiaPackage {engineeringPerspective = ArcadiaEngineeringPerspective::SystemAnalysis;}
		doc /* Defines the system’s intended behavior and responsibilities in response to stakeholder needs.
		Describes system functions, interfaces, and interactions, independently from implementation choices.
		Serves as a basis for the logical architecture. */
		package Functions {
			private import Data::*;
			action 'Root Function' : Function {
				allocation : Realization allocate OA::Functions::'Root Activity' to self;
				action 'Move Cursor' : Function;
			}
		}
		package Capabilities;
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part system : Component;
		}
		package Requirements {
			requirement <'SR1'> 'Cursor Control' {
				doc /* The user shall be able to move the cursor on the screen by moving the mouse. */
			}
		}
	}

	package <LA> 'Logical Architecture' {
		metadata ArcadiaPackage {engineeringPerspective = ArcadiaEngineeringPerspective::LogicalArchitecture;}
		doc /* Defines the logical architecture of the system.
		Contains logical components, functions, and their interactions, abstracted from implementation details.
		Serves as a bridge between system needs and physical design. */
		package Functions {
			private import Data::*;
			private import Interfaces::*;

			action 'Root Function' : Function {
				allocation : Realization allocate SA::Functions::'Root Function' to self;
	   	    	action 'Capture Movement' : Function {
	            	@StatusInfo {status = StatusKind::tbd;}
	   	    		//Corresponds to the description field in Capella
	        		doc description /*Interpret raw optical data into motion vectors.*/
	            	//Corresponds to a Capella Function Output Port that carries several Exchange Items: a generic port and one typed subset for each Exchange Item
	            	out 'FOP 1' [0..*] : ExchangeItem;
	            	ref item :> 'FOP 1' : 'Raw Optical Data X' [0..*];
	            	ref item :> 'FOP 1' : 'Raw Optical Data Y' [0..*];
	            	// Corresponds to a Capella Function Realization: this Logical Function realizes the System Function 'Move Cursor'.
	            	// The Realization is owned by the realizing element, which is designated by 'self'.
	            	allocation : Realization allocate SA::Functions::'Root Function'.'Move Cursor' to self;
	            	//Corresponds to a Capella Property Value Group and its Property Values (native Capella property values have no unit)
	            	attribute 'Safety' {
	            		attribute 'Safety Class' : Integer = 2;
	            		attribute 'Certified' : Boolean = false;
	            	}
	        	}

	   	    	action 'Transform Raw Optical Data' : Function {
	   	    		in 'FIP 2' [0..*] : ExchangeItem;
	   	    		ref item :> 'FIP 2' : 'Raw Optical Data X' [0..*];
	   	    		ref item :> 'FIP 2' : 'Raw Optical Data Y' [0..*];
	   	    		// This Logical Function also realizes the System Function 'Move Cursor' (a System Function can be realized by several Logical Functions).
	   	    		allocation : Realization allocate SA::Functions::'Root Function'.'Move Cursor' to self;
	   	    		// A Function Output Port that carries one Exchange Item is typed by it
	   	    		out 'FOP 3' : 'Motion Vector';
	   	    	}

	   	    	action 'Update Pointer Position' : Function {
	   	    		in 'FIP 4' : 'Motion Vector';
	   	    	}

	   	    	// A Functional Exchange that carries several Exchange Items (FE-06, migrated models only): one typed subset of its payload for each Exchange Item.
	   	    	flow 'Optical Data' : FunctionalExchange
	   	    		from 'Capture Movement'.'FOP 1' to 'Transform Raw Optical Data'.'FIP 2' {
	   	    		ref item :> payload : 'Raw Optical Data X' [0..*];
	   	    		ref item :> payload : 'Raw Optical Data Y' [0..*];
	   	    	}

	   	    	// A Functional Exchange that carries one Exchange Item redefines its payload.
	   	    	flow 'Motion Data' : FunctionalExchange
	   	    		from 'Transform Raw Optical Data'.'FOP 3' to 'Update Pointer Position'.'FIP 4' {
	   	    		ref item :>> payload : 'Motion Vector' [*];
	   	    	}


	   	    	// An empty Functional Chain: no involvement (a placeholder, to be refined later)
	   	    	action 'stop movement' : FunctionalChain;

	   	    	// A Capella Function Package owned by a function: a package nested in the action
	   	    	package 'Motion Filtering' {
	   	    		action 'Filter Noise' : Function;
				}
				
	   	    	// A composite Functional Chain: it references the chain 'read movement' owned by the Capability 'Move Cursor on Screen', and is assembled with
	   	    	// 'Update Pointer Position' by the exchange 'Motion Data', which starts from a function inside the referenced chain
	   	    	action 'move pointer' : FunctionalChain {
	   	    		perform action 'read movement' references Capabilities::'Move Cursor on Screen'.'read movement' :> referencedFunctionalChains;
	   	    		perform action 'Update Pointer Position' references 'Root Function'.'Update Pointer Position' :> involvedFunctions;
	   	    		flow :> 'Motion Data', involvedFunctionalExchanges of 'Motion Vector' from 'read movement'.'Transform Raw Optical Data'.FOP3 to 'Update Pointer Position'.FIP4;
	   	    	}

	   	    	// A Capella Logical Data Flow Blank diagram: a view usage typed by the Arcadia view definition LDFB (short name of
	   	    	// 'Logical Data Flow Blank'), owned like the diagram in Capella (here by the function it is created on).
	   	    	view 'Optical Data Flow' : LDFB {
	   	    		expose 'Capture Movement';
	   	    		expose 'Transform Raw Optical Data';
	   	    		expose 'Update Pointer Position';
	   	    	}
	   	    }

			// A Capella Function Package: a plain nested package
			package 'Power Management' {
				action 'Manage Power' : Function;
			}
    	}

		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			occurrence 'Detect Movement' : Capability;

			occurrence 'Move Cursor on Screen' : Capability  {
				ref action :>> involvedFunctions = ('Root Function'.'Capture Movement', 'Root Function'.'Transform Raw Optical Data');
				// A Capability can include other Capabilities
				ref occurrence :>> includedCapabilities = ('Detect Movement');
				ref part :>> involvedComponents = (system.'Optical Sensor Unit', system.'Mouse Controller');

				// A Functional Chain owned by the Capability (as in Capella, where a Functional Chain can be owned
				// by a Function or by a Capability). A chain owned by the Capability is involved by construction:
				// involvedFunctionalChains only lists the chains owned elsewhere.
				action 'read movement' : FunctionalChain {
					perform action 'Capture Movement' references 'Root Function'.'Capture Movement' :> involvedFunctions;
					perform action 'Transform Raw Optical Data' references 'Root Function'.'Transform Raw Optical Data' :> involvedFunctions;
					flow :> 'Root Function'.'Optical Data', involvedFunctionalExchanges from 'Capture Movement'.FOP1 to 'Transform Raw Optical Data'.FIP2;
				}

				// A Scenario owned by the Capability: the Capella scenario of functional exchanges between components (SC-01).
				// A lifeline is a reference to a component (SC-02); it inherits the functions that the component performs (SC-04).
				action '[ES] Read movement' : Scenario {
					ref part 'Optical Sensor Unit' :> system.'Optical Sensor Unit' {
						perform action :>> 'Root Function'.'Capture Movement';
					}
					ref part 'Mouse Controller' :> system.'Mouse Controller' {
						perform action :>> 'Root Function'.'Transform Raw Optical Data';
					}
					// A message that carries a functional exchange is a flow that specializes it (SC-05).
					flow 'Optical Data' :> 'Root Function'.'Optical Data'
						from 'Optical Sensor Unit'.'Capture Movement'.FOP1 to 'Mouse Controller'.'Transform Raw Optical Data'.FIP2;
					// The time axis is one chain of successions (SC-09).
					succession first 'Optical Sensor Unit'.'Capture Movement' then 'Optical Data';
					succession first 'Optical Data' then 'Mouse Controller'.'Transform Raw Optical Data';
				}
			}

			occurrence 'Provide Interface to User' : Mission  {
				ref occurrence :>> exploitedCapabilities = ('Move Cursor on Screen');
				ref part :>> involvedComponents = (system.'Optical Sensor Unit', system.'Mouse Controller');
			}

			// A Capella Capability Package
			package 'Maintenance';
		}
		// A Capella Interface Package
		package Interfaces {
			private import Data::*;
			package 'User Interfaces';
			// An Interface: a set of Exchange Items that Component Ports provide or require
			item 'Optical Data' : Interface {
				ref item :> exchangeItems : 'Raw Optical Data X' [0..*];
				ref item :> exchangeItems : 'Raw Optical Data Y' [0..*];
			}
		}
		package Data {
   	    	// A Capella Exchange Item: an item definition that specializes ExchangeItem
   	    	item def 'Raw Optical Data X' :> ExchangeItem;
   	    	item def 'Raw Optical Data Y' :> ExchangeItem;
   	    	item def 'Motion Vector' :> ExchangeItem;
		}
		package Data {
			// A Capella Data Package, here with an exchange item
			package 'Status Data' {
				item def 'Battery Level' :> ExchangeItem;
			}
		}
		package Structure {
			private import Functions::*;
			private import Data::*;
			private import Interfaces::*;
			// A Capella Component Package (here for actors)
			package 'External Actors' {
				part technician : Component {
					:>> isActor = true;
				}
			}
			part computerUser : Component {
				:>> isActor = true;
			}

			part system : Component{
				// Corresponds to a Capella Component Realization: the Logical system realizes the System Analysis system.
				allocation : Realization allocate SA::Structure::system to self;

				part 'Optical Sensor Unit' : Component {
				    doc description /*Captures surface movement using optical detection.*/
	                :>> isActor = false;
	                :>> isHuman = false;
	                perform 'Root Function'.'Capture Movement';
	                port 'Cable Connector' : ComponentPort  {
		               	// One directed feature for each Exchange Item that goes through the port
		               	out item rawOpticalDataX : 'Raw Optical Data X' [0..*];
		               	out item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
		               	:>> portDirection = FeatureDirectionKind::'out';
		               	ref item :>> allocatedFunctionPorts = ('Root Function'.'Capture Movement'.'FOP 1');
	                }
	                allocation : FunctionPortAllocation allocate 'Capture Movement'.FOP1 to 'Cable Connector';
			 	}

				part 'Mouse Controller' : Component {
	                doc description /*Manages mouse peripherals*/
	                // A Capella Component Package owned by a component: a package nested in the part
	                package 'Mechanical Parts' {
	                	part 'Mouse Casing' : Component;
	                }
	                :>> isActor = false;
	                :>> isHuman = false;
	                perform 'Root Function'.'Transform Raw Optical Data';
	                port 'Cable Connector' : ComponentPort {
		               	in item rawOpticalDataX : 'Raw Optical Data X' [0..*];
		               	in item rawOpticalDataY : 'Raw Optical Data Y' [0..*];
		               	:>> portDirection = FeatureDirectionKind::'in';
		               	ref item :>> allocatedFunctionPorts = ('Root Function'.'Transform Raw Optical Data'.'FIP 2');
	                }
	                allocation : FunctionPortAllocation allocate 'Transform Raw Optical Data'.FIP2 to 'Cable Connector';
			 	}

				// An interface between 2 components Ports
				interface cable : ComponentExchange
					connect 'Optical Sensor Unit'.'Cable Connector' to 'Mouse Controller'.'Cable Connector' {
			        // The Exchange Items conveyed by this Component Exchange: one flow for each Exchange Item
			        flow of 'Raw Optical Data X' from cp1.rawOpticalDataX to cp2.rawOpticalDataX;
			        flow of 'Raw Optical Data Y' from cp1.rawOpticalDataY to cp2.rawOpticalDataY;
	        		// A Functional Exchange allocated to this Component Exchange (Capella: ComponentExchangeFunctionalExchangeAllocation).
	        		// The allocation is owned by the Component Exchange, which is designated by 'self'.
	        		allocation : ExchangeAllocation allocate 'Root Function'.'Optical Data' to self;
					}

				// A Capella Logical Architecture Blank diagram: a view usage typed by LAB ('Logical Architecture Blank'), owned by the component
				view 'Mouse Logical Architecture' : LAB {
					expose 'Optical Sensor Unit';
					expose 'Mouse Controller';
				}
			}
		}

		package Requirements {
			// 'R1' and 'R1.1' are the IDs (short names) of the requirements.
			// A nested requirement is a sub-requirement: 'Movement Capture' requires 'Optical'.
			requirement <'R1'> 'Movement Capture' {
				doc /* The mouse shall capture the movement of the user. */
				requirement <'R1.1'> Optical {
					doc /* The mouse should capture movement using optical detection */
				}
			}
			// A derivation is a trace between requirements, here from the system analysis to the logical architecture
			#derivation connection {
				end #original ::> SA::Requirements::'Cursor Control';
				end #derive ::> 'Movement Capture';
			}
		}
	}

	package <PA> 'Physical Architecture' {
		metadata ArcadiaPackage {engineeringPerspective = ArcadiaEngineeringPerspective::PhysicalArchitecture;}
		doc /* Defines the physical components and their interactions that realize the logical architecture.
		Includes hardware, software, and communication elements, with consideration for implementation constraints.
		Supports integration, validation, and preparation for deployment. */
		package Functions {
			private import Data::*;
			action 'Root Function' : Function {
				allocation : Realization allocate LA::Functions::'Root Function' to self;
			}
		}
		package Capabilities;
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part system : Component{
				allocation : Realization allocate LA::Structure::system to self;

				part 'Optical Sensor Module' : BehaviorComponent {
				    doc description /*Captures surface movement using optical detection.*/
	                // The Optical Sensor Module satisfies the requirement; the satisfy is owned by the satisfying element
	                satisfy LA::Requirements::'Movement Capture'.Optical;
	                :>> isActor = false;
	                :>> isHuman = false;
	                //A Property Value in a model created in SysML v2 carries its unit. The description of a property value is a doc.
	                attribute 'Mass' = 0.4 [kg] {
	                	doc description /*Mass of the module without cable.*/
	                }
	                attribute 'Budget' {
	                	attribute 'Power' = 2.5 [W];
	                }
	            }

				// Another Physical Behavior Component: embedded software.
				part 'Mouse Firmware' : BehaviorComponent {
				    doc description /*Embedded software interpreting the raw optical data into motion vectors.*/
				}

				// A Physical Node Component: it hosts the two Behavior Components, which are deployed on it (not contained in it).
				// The Deployments are stored in the Node, which is designated by 'self'.
				part 'Mouse PCB' : NodeComponent {
				    doc description /*Printed circuit board hosting the mouse electronics and software.*/
				    allocation : Deployment allocate system.'Optical Sensor Module' to self;
				    allocation : Deployment allocate system.'Mouse Firmware' to self;
				    // A Physical Port: a point of connection of the node, not oriented
				    port 'Board Connector' : PhysicalPort;
				}

				// Another Physical Node Component: the Node 'Mouse PCB' is deployed on it, instead of being contained in it.
				part 'Mouse Casing' : NodeComponent {
				    doc description /*Casing of the mouse, which hosts the printed circuit board.*/
				    allocation : Deployment allocate system.'Mouse PCB' to self;
				    port 'Cable Outlet' : PhysicalPort;
				}

				// A Physical Link between the Physical Ports of two Node Components
				interface 'Internal Wiring' : PhysicalLink connect 'Mouse PCB'.'Board Connector' to 'Mouse Casing'.'Cable Outlet';
	        }
		}
		package Requirements;
	}

	package <EPBS> 'EPBS Architecture' {
		metadata ArcadiaPackage {engineeringPerspective = ArcadiaEngineeringPerspective::EPBS;}
		doc /* Defines the configuration of the system as delivered to the customer.
		Describes the breakdown of end products into configuration items, and their traceability to physical components.
		Supports verification, acceptance, and product management. */
		package Capabilities;
		package Structure {
			part system : ConfigurationItem {
				:>> kind = ConfigurationItemKind::SystemCI;
				allocation : Realization allocate PA::Structure::system to self;
				part <'PCBA-01'> 'Electronic Board' : ConfigurationItem {
					doc description /*The printed circuit board, with its sensor module, delivered as one item.*/
					:>> kind = ConfigurationItemKind::HWCI;
					allocation : Realization allocate PA::Structure::system.'Mouse PCB' to self;
					allocation : Realization allocate PA::Structure::system.'Optical Sensor Module' to self;
				}
				part <'FW-01'> Firmware : ConfigurationItem {
					:>> kind = ConfigurationItemKind::CSCI;
					allocation : Realization allocate PA::Structure::system.'Mouse Firmware' to self;
				}
				part Casing : ConfigurationItem {
					:>> kind = ConfigurationItemKind::COTSCI;
					allocation : Realization allocate PA::Structure::system.'Mouse Casing' to self;
				}
			}
		}
		package Requirements;
	}
}

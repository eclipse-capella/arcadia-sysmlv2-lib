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
 *     Obeo - EPBS example
 */
occurrence def <MOUSE> 'Optical Mouse' {
	private import Arcadia::*;

	package <PA> 'Physical Architecture' {
		metadata ArcadiaPackage { engineeringPerspective = ArcadiaEngineeringPerspective::PhysicalArchitecture; }
		package Structure {
			part system : Component {
				part 'Mouse Body' : NodeComponent {
					part 'Main Board' : NodeComponent;
					part 'Optical Sensor' : NodeComponent;
					part 'Left Switch' : NodeComponent;
					part 'Right Switch' : NodeComponent;
				}
				part Firmware : BehaviorComponent;
				part 'USB Cable' : NodeComponent;
			}
		}
	}

	package <EPBS> 'EPBS Architecture' {
		metadata ArcadiaPackage { engineeringPerspective = ArcadiaEngineeringPerspective::EPBS; }
		// CI-10: no functions, interfaces or data in the EPBS
		package Capabilities {
			private import Structure::*;
			occurrence 'Assemble Mouse' : Capability {
				// SC-31: a scenario of the EPBS: its lifelines are configuration items, written as the lifelines of components.
				// It has no message: the EPBS has no interface and no exchange item
				action 'Assemble electronics' : Scenario {
					ref part 'Main Board' :> system.'Electronic Assembly'.'Main Board';
					ref part Firmware :> system.'Electronic Assembly'.Firmware;
				}
			}
		}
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
}

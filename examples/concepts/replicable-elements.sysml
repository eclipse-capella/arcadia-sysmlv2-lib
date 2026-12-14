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
 *     Obeo - mapping example for replicable elements
 */
occurrence def <NET> 'Network Example' {
	private import Arcadia::*;
	private import ScalarValues::*;
	metadata ArcadiaPackage { engineeringPerspective = ArcadiaEngineeringPerspective::SystemEngineering; }

	// STRUCT-15, REC-09: the replicable elements are kept at the root of the model, outside the perspectives
	package 'Replicable Elements' {
		// REC-01: a REC is a package with one definition per root element of the REC
		package 'Unit Network Adapter' {
			// REC-11: the purpose of the REC
			doc /* Network adapter reused in each unit of the system. */
			action def 'Run Network Tests' :> Function;
			part def 'Network Adapter' :> Component {
				port p1 : ComponentPort;
				port p2 : ComponentPort;
				// REC-04: a value that a replica changes is given with default
				attribute rate : Real default 100.0;
				// REC-02: the pattern performs a function; each replica says which function of the functional breakdown it performs
				perform action test : 'Run Network Tests';
			}
		}
		package 'Board' {
			part def Board :> NodeComponent;
		}
		// REC-08: a REC composed of replicas of another REC
		package 'Rack' {
			part def Rack :> NodeComponent {
				part 'Board 1' : 'Board'::Board;
				part 'Board 2' : 'Board'::Board;
			}
		}
	}

	package <LA> 'Logical Architecture' {
		metadata ArcadiaPackage { engineeringPerspective = ArcadiaEngineeringPerspective::LogicalArchitecture; }
		package Functions {
			action 'Root Function' : Function {
				// REC-02: a root function of a replica stays in the functional breakdown, with the name of the replica
				action 'Run Network Tests - CMU' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests';
				action 'Run Network Tests - PVDU' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests';
			}
		}
		package Structure {
			part system : Component {
				// REC-02: a replica is a usage typed by the definition of the REC
				part 'Network Adapter - CMU' : 'Replicable Elements'::'Unit Network Adapter'::'Network Adapter' {
					perform action :>> test references Functions::'Root Function'.'Run Network Tests - CMU';
				}
				part 'Network Adapter - PVDU' : 'Replicable Elements'::'Unit Network Adapter'::'Network Adapter' {
					perform action :>> test references Functions::'Root Function'.'Run Network Tests - PVDU';
					// REC-04: changes made in a replica
					port in1 :>> p1;
					attribute :>> rate = 250.0;
					part 'Extra Unit' : Component;
				}
				part 'Video Unit' : Component {
					port q : ComponentPort;
				}
				// REC-03: an inherited element is designated through the replica
				interface 'Video Link' : ComponentExchange connect 'Network Adapter - PVDU'.in1 to 'Video Unit'.q;
			}
		}
	}

	package <PA> 'Physical Architecture' {
		metadata ArcadiaPackage { engineeringPerspective = ArcadiaEngineeringPerspective::PhysicalArchitecture; }
		package Structure {
			part system : Component {
				// REC-08: a replica of a composed REC; its boards are inherited
				part 'Rack 1' : 'Replicable Elements'::'Rack'::Rack;
			}
		}
	}
}

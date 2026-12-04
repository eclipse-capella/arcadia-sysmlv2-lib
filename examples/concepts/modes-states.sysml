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
 *     Obeo - modes and states example
 */
occurrence def <MOUSE> 'Optical Mouse' {
	private import Arcadia::*;

	package <SA> 'System Analysis' {
		package Data {
			// MS-08: the item carried by a functional exchange that triggers a transition
			item def 'Power On' :> ExchangeItem;
			item def 'Power Off' :> ExchangeItem;
			item def 'Sensor Failure' :> ExchangeItem;
			item def 'Sensor Repaired' :> ExchangeItem;
			item def 'Activate' :> ExchangeItem;
			item def 'Deactivate' :> ExchangeItem;
			item def 'Sleep' :> ExchangeItem;
			item def 'Wake Up' :> ExchangeItem;
			item def 'Switch Precision' :> ExchangeItem;
			// MS-20: the item created for a function that triggers a transition, named after the function
			item def 'Run Self Test' :> ExchangeItem;
		}
		package Functions {
			action 'Root Function' : Function {
				action 'Move Cursor' : Function;
				action 'Light Surface' : Function;
				action 'Run Self Test' : Function;
			}
		}
		package Structure {
			private import Data::*;
			// MS-06: the sub-modes a history can resume
			enum def 'active Modes' { precise; fast; }
			part system : Component {
				perform action 'move cursor' :> Functions::'Root Function'.'Move Cursor';
				perform action 'light surface' :> Functions::'Root Function'.'Light Surface';
				perform action 'run self test' :> Functions::'Root Function'.'Run Self Test';

				// MS-01, MS-02: a machine of modes (expected, chosen behaviors). The nature is carried by the machine
				#modes exhibit state 'Operating Modes' {
					entry; then off;
					state off;
					state on {
						// MS-12: the function launched on entry, during and on exit of the mode
						entry 'run self test'; then idle;
						do 'light surface';
						state idle;
						// MS-14: a function available in a mode: it may be performed while the mode is active ("do" launches it, MS-12)
						state tracking { perform 'move cursor' [0..*]; }
						// MS-08: the trigger is the item of a functional exchange (written with "via <port>" when received through a port)
						transition 'start tracking' first idle accept 'Power On' then tracking;
						// MS-20: the trigger is the realization of a function
						transition 'self test' first tracking accept 'Run Self Test' then idle;
					}
					transition 'power on' first off accept 'Power On' then on;
					transition 'power off' first on accept 'Power Off' then off;
				}

				// MS-01, MS-02: a machine of states (undergone behaviors), concurrent with the machine of modes
				#undergoneStates exhibit state 'Sensor States' {
					entry; then healthy;
					state healthy;
					state failed;
					transition 'sensor failure' first healthy accept 'Sensor Failure' then failed;
					transition 'sensor repaired' first failed accept 'Sensor Repaired' then healthy;
				}

				// MS-06: a history, emulated. 'active last' records the last sub-mode of 'active' (in the entry of each sub-mode);
				// 'active resuming' tells that 'active' is entered through its history ('wake up') and not by a normal entry ('activate')
				attribute 'active last' : 'active Modes' = 'active Modes'::precise;
				attribute 'active resuming' : ScalarValues::Boolean = false;
				#modes exhibit state 'Power Modes' {
					entry; then stopped;
					state stopped;
					state active {
						// the transient state 'dispatch' is left at once: towards the initial sub-mode, or the last one when 'active resuming'
						entry; then dispatch;
						state dispatch;
						state precise { entry action { assign 'active last' := 'active Modes'::precise; assign 'active resuming' := false; } }
						state fast { entry action { assign 'active last' := 'active Modes'::fast; assign 'active resuming' := false; } }
						transition first dispatch if not 'active resuming' then precise;
						transition first dispatch if 'active resuming' and 'active last' == 'active Modes'::precise then precise;
						transition first dispatch if 'active resuming' and 'active last' == 'active Modes'::fast then fast;
						transition 'switch precision' first precise accept 'Switch Precision' then fast;
					}
					state sleeping;
					transition 'activate' first stopped accept 'Activate' then active;
					transition 'deactivate' first active accept 'Deactivate' then stopped;
					transition 'sleep' first active accept 'Sleep' then sleeping;
					// the transition to the history sets 'active resuming'
					transition 'wake up' first sleeping accept 'Wake Up' do action { assign 'active resuming' := true; } then active;
				}
			}
		}
	}

	package <LA> 'Logical Architecture' {
		package Structure {
			private import SA::Data::*;
			part system : Component {
				allocation : Realization allocate SA::Structure::system to self;
				#modes exhibit state 'Operating Modes' {
					entry; then off;
					// MS-15: a mode or a state realizes a mode or a state of the previous perspective
					state off { allocation : Realization allocate SA::Structure::system.'Operating Modes'.off to self; }
					state on {
						allocation : Realization allocate SA::Structure::system.'Operating Modes'.on to self;
						entry; then idle;
						state idle;
						state tracking;
					}
					transition 'power on' first off accept 'Power On' then on;
					transition 'power off' first on accept 'Power Off' then off;
				}
			}
		}
	}
}

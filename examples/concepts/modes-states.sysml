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
		}
		package Interfaces {
			// MS-08, MS-20: an item created for a trigger (a function, or an exchange without item) is owned by the package Interfaces
			item def 'Run Self Test' :> ExchangeItem;
			item def 'Halt' :> ExchangeItem;
			item def 'Calibrate' :> ExchangeItem;
			item def 'Test Sensor' :> ExchangeItem;
			item def 'Resume' :> ExchangeItem;
		}
		package Functions {
			action 'Root Function' : Function {
				action 'Move Cursor' : Function;
				action 'Light Surface' : Function;
				action 'Run Self Test' : Function;
			}
		}
		package Capabilities {
			// MS-14: a capability that is available in a mode (see its allocation in the component)
			occurrence 'Point on Screen' : Capability;
		}
		package Structure {
			private import Data::*;
			private import Interfaces::*;
			// MS-06: the sub-modes a history can resume
			enum def 'active Modes' { precise; fast; }
			// MS-16, fork: the states of each region of the parallel state that a fork can target
			enum def 'checking calibration States' { calibrating; calibrated; }
			enum def 'checking testing States' { testing1; tested; }
			part system : Component {
				perform action 'move cursor' :> Functions::'Root Function'.'Move Cursor';
				perform action 'light surface' :> Functions::'Root Function'.'Light Surface';
				perform action 'run self test' :> Functions::'Root Function'.'Run Self Test';
				// MS-08: the component port through which a trigger is received
				port 'power button' : ComponentPort { in item powerOn : 'Power On' [0..*]; }
				attribute 'battery level' : ScalarValues::Real;
				attribute 'shutdown time' : Time::TimeInstantValue;

				// MS-01, MS-02: a machine of modes (expected, chosen behaviors). The nature is carried by the machine
				#modes exhibit state 'Operating Modes' [1] {
					// MS-04: the initial transition, from the start of the machine; it can be named
					transition 'start to off' first start then off;
					state off;
					state on {
						// MS-12: the function launched on entry, during and on exit of the mode
						entry 'run self test';
						transition first start then idle;
						do 'light surface';
						state idle;
						// MS-14: a function available in a mode: it may be performed while the mode is active ("do" launches it, MS-12)
						state tracking { perform 'move cursor' [0..*]; }
						// MS-08: the trigger is the item of a functional exchange (written with "via <port>" when received through a port)
						// MS-11: the effect of the transition launches a function
						transition 'start tracking' first idle accept 'Power On' do 'move cursor' then tracking;
						// MS-20: the trigger is the realization of a function
						transition 'self test' first tracking accept 'Run Self Test' then idle;
					}
					// MS-08: the trigger is received through a component port
					transition 'power on' first off accept 'Power On' via 'power button' then on;
					transition 'power off' first on accept 'Power Off' then off;
					// MS-07: a transition between two levels, written in their common ancestor, in dotted notation
					transition 'failure while tracking' first on.tracking accept 'Sensor Failure' then off;
					// MS-13: a change event, written as a Boolean expression
					transition 'battery low' first on accept when 'battery level' < 5.0 then off;
					// MS-13: time events, after a duration and at an instant
					transition 'idle timeout' first on accept after 600 [SI::s] then off;
					transition 'planned shutdown' first on accept at 'shutdown time' then off;
					// MS-10: a guard, written as a Boolean expression
					transition 'wake up' first off if 'battery level' > 20.0 then on;
				}
				// MS-14: a capability available in a mode is allocated to the mode, in the component
				allocate Capabilities::'Point on Screen' to 'Operating Modes'.on;

				// MS-01, MS-02: a machine of states (undergone behaviors), concurrent with the machine of modes
				#undergoneStates exhibit state 'Sensor States' [1] {
					transition first start then healthy;
					state healthy;
					state failed;
					// MS-11: the effect of the transition sends an item, here to the component itself. The example shows the writing:
					// it does not say how the item reaches the other machine of the component
					transition 'sensor failure' first healthy accept 'Sensor Failure' do send new 'Power Off'() to system then failed;
					transition 'sensor repaired' first failed accept 'Sensor Repaired' then healthy;
				}

				// MS-06: a history, emulated. 'active last' records the last sub-mode of 'active' (in the entry of each sub-mode);
				// 'active resuming' tells that 'active' is entered through its history ('wake up') and not by a normal entry ('activate')
				attribute 'active last' : 'active Modes' := 'active Modes'::precise;
				attribute 'active resuming' : ScalarValues::Boolean := false;
				#modes exhibit state 'Power Modes' [1] {
					transition first start then stopped;
					state stopped;
					state active {
						// the transient state 'dispatch' is left at once: towards the initial sub-mode, or the last one when 'active resuming'
						transition first start then dispatch;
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

				// MS-16, fork: the target of each region, and whether the parallel state is entered through the fork
				attribute 'checking calibration target' : 'checking calibration States' := 'checking calibration States'::calibrating;
				attribute 'checking testing target' : 'checking testing States' := 'checking testing States'::testing1;
				attribute 'checking forking' : ScalarValues::Boolean := false;
				// MS-16: terminate, fork, join, entry point and exit point
				#modes exhibit state 'Service Modes' [1] {
					transition first start then standby;
					state standby;
					// join: each region ends in 'done'; the transition without trigger waits for all the regions
					// fork: each region starts in a transient state 'dispatch', left at once towards its initial state, or towards
					// the target recorded by the fork
					state checking parallel {
						exit action { assign 'checking forking' := false; }
						state calibration {
							transition first start then dispatch;
							state dispatch;
							transition first dispatch if not 'checking forking' then calibrating;
							transition first dispatch if 'checking forking' and 'checking calibration target' == 'checking calibration States'::calibrating then calibrating;
							transition first dispatch if 'checking forking' and 'checking calibration target' == 'checking calibration States'::calibrated then calibrated;
							state calibrating;
							state calibrated;
							transition first calibrating accept 'Calibrate' then calibrated;
							transition first calibrated then done;
						}
						state testing {
							transition first start then dispatch;
							state dispatch;
							transition first dispatch if not 'checking forking' then testing1;
							transition first dispatch if 'checking forking' and 'checking testing target' == 'checking testing States'::testing1 then testing1;
							transition first dispatch if 'checking forking' and 'checking testing target' == 'checking testing States'::tested then tested;
							state testing1;
							state tested;
							transition first testing1 accept 'Test Sensor' then tested;
							transition first tested then done;
						}
					}
					state ready;
					transition 'start checks' first standby accept 'Resume' then checking;
					// fork: the sensor is already calibrated: the calibration region starts in 'calibrated', not in its initial state
					transition 'skip calibration' first standby accept 'Calibrate' do action {
						assign 'checking calibration target' := 'checking calibration States'::calibrated;
						assign 'checking testing target' := 'checking testing States'::testing1;
						assign 'checking forking' := true;
					} then checking;
					transition 'checks done' first checking then ready;
					// terminate: stops the whole machine
					state halted { do action { terminate 'Service Modes'; } }
					transition 'halt' first ready accept 'Halt' then halted;
					// entry point and exit point: transient states of the composite state
					state running {
						transition first start then loaded;
						state loaded;
						state 'entry point';
						state 'exit point';
						transition first 'entry point' then loaded;
						transition first loaded accept 'Halt' then 'exit point';
					}
					transition 'run' first ready accept 'Resume' then running.'entry point';
					transition 'leave' first running.'exit point' then ready;
				}
			}
		}
	}

	package <LA> 'Logical Architecture' {
		package Structure {
			private import SA::Data::*;
			part system : Component {
				allocation : Realization allocate SA::Structure::system to self;
				#modes exhibit state 'Operating Modes' [1] {
					// MS-15: the initial transition realizes that of the previous perspective
					transition first start then off { allocation : Realization allocate SA::Structure::system.'Operating Modes'.'start to off' to self; }
					// MS-15: a mode or a state realizes a mode or a state of the previous perspective
					state off { allocation : Realization allocate SA::Structure::system.'Operating Modes'.off to self; }
					state on {
						allocation : Realization allocate SA::Structure::system.'Operating Modes'.on to self;
						transition first start then idle;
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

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
 *     Obeo - mapping example for Function
 */
package FunctionConceptExample {
	private import Arcadia::*;

	package Interfaces {
		item def 'Raw Optical Data' :> ExchangeItem;
	}

	package Functions {
		private import Interfaces::*;
		// FUNC-01: a function
		action 'Root Function' : Function {
			// FUNC-02: sub-functions are nested action usages typed by Function
			action 'Capture Movement' : Function {
				// FPORT-02: an output port named 'FOP 1'; FPORT-03: it carries the exchange item 'Raw Optical Data'
				out 'FOP 1' : 'Raw Optical Data';
			}
			action 'Transform Raw Optical Data' : Function {
				// FPORT-01: an input port named 'FIP 1'
				in 'FIP 1' : 'Raw Optical Data';
			}
			// FUNC-03: a routing function is a function typed by one of the five routing definitions
			action 'Duplicate Raw Optical Data' : DuplicateFunction {
				in 'FIP 1' : 'Raw Optical Data';
				out 'FOP 1' : 'Raw Optical Data';
				out 'FOP 2' : 'Raw Optical Data';
			}
		}
	}
}

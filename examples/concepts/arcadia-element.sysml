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
 *     Obeo - mapping example for ArcadiaElement
 */
package ArcadiaElementConceptExample {
	private import Arcadia::*;
	private import SI::kg;
	private import ModelingMetadata::*;

	// ELEM-01: every Arcadia element specializes ArcadiaElement (here through Component)
	// ELEM-02: name
	part 'Optical Sensor Unit' : Component {
		// ELEM-03: description
		doc description /*Captures surface movement using optical detection.*/
		// ELEM-07: progress status
		@StatusInfo {status = StatusKind::tbd;}
		// ELEM-09: property value
		attribute 'Mass' = 0.4 [kg];
		// ELEM-12: a constraint written as an expression, owned by the element it constrains
		assert constraint 'Light enough' { 'Mass' <= 0.5 [kg] }
	}
	part 'Sensor Board' : Component {
		// ELEM-17: traces drawn by the modeler, a generic trace and a justification link
		dependency from 'Sensor Board' to 'Optical Sensor Unit';
		dependency from 'Sensor Board' to 'Optical Sensor Unit'::Mass { doc /* Justification link */ }
	}
	part 'Mouse Controller' : Component;
	// ELEM-12: a constraint written as text: a comment about the constrained elements
	comment 'Same supplier' about 'Optical Sensor Unit', 'Mouse Controller'
		/* The sensor unit and the controller come from the same supplier. */
}

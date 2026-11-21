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
 *     Obeo - library evolutions since the initial implementation
 */

library package Arcadia {
    private doc /* Version 0.2.0 */
    private import ScalarValues::Boolean;
    private import ScalarValues::String;
	private import StandardViewDefinitions::*;

	abstract occurrence def ArcadiaElement {
    	private doc /* Reusable structure shared by all Arcadia elements.*/
    }

    metadata def ArcadiaPackage {
		private doc /* Used to annotate the top-level element of an Arcadia model and its engineering perspective packages (OA, SA, LA, PA, EPBS) */
		:> annotatedElement : SysML::Package;
		:> annotatedElement : SysML::OccurrenceDefinition;
		enum engineeringPerspective : ArcadiaEngineeringPerspective;
     }

	enum def ArcadiaEngineeringPerspective :> String {
    	private doc /* flag to indicate which engineering perspective you're in.*/
       	enum OperationalAnalysis = "Operational Analysis";
       	enum SystemAnalysis = "System Analysis";
       	enum LogicalArchitecture = "Logical Architecture";
       	enum PhysicalArchitecture = "Physical Architecture";
       	enum EPBS = "EPBS Architecture";
      	enum Generic = "Generic";
       	enum SystemEngineering = "System Engineering";
  	}

	part def Component :> ArcadiaElement {
		private doc /* A generic Arcadia component, used across all Arcadia engineering perspectives. */
    	attribute isActor : Boolean default false;
    	attribute isHuman : Boolean default false;
    	alias allocatedFunctions for performedActions;
		alias subComponents for subparts;
	}

	part def NodeComponent :> Component {
		private doc /* A Physical Architecture component of Node nature: a physical platform that hosts deployed components,
		 * Behavior Components or Node Components (see Deployment). The actors of the Physical Architecture are Node Components. */
	}

	part def BehaviorComponent :> Component {
		private doc /* A Physical Architecture component of Behavior nature: it carries allocated functions and component exchanges,
		 * and is deployed on a Node Component, not contained in it (see Deployment). */
	}

	allocation def Deployment :> ArcadiaElement {
		private doc /* A generic Arcadia Deployment, used in the Physical Architecture: a component (deployedElement) is deployed on
		 * another component (location), instead of being contained in it. Typically a Behavior Component or a Node Component
		 * is deployed on a Node Component.
		 * A Deployment is stored in the location component, and is written
		 * 'allocation : Deployment allocate <deployed component> to self;'. */
		end deployedElement : Component;
		end location : Component;
	}

	port def PhysicalPort :> ArcadiaElement {
		private doc /* A generic Arcadia Physical Port: a point of connection of a hosting component (a Node Component, or the system
		 * and the actors before the Physical Architecture) with its environment. A Physical Port is not oriented.
		 * It references the Component Ports of the hosted components that are accessible through it. */
		ref port allocatedComponentPorts: ComponentPort [*];
	}

	interface def PhysicalLink :> ArcadiaElement {
		private doc /* A generic Arcadia Physical Link: a means of communication, transport or routing between two hosting components,
		 * used as a support for Component Exchanges. It connects two Physical Ports.
		 * Component Exchanges are allocated to a Physical Link with ComponentExchangeAllocation usages. */
		end pp1 : PhysicalPort;
		end pp2 : PhysicalPort;
	}

	item def PhysicalPath :> ArcadiaElement {
		private doc /* A generic Arcadia Physical Path: an ordered set of references to Physical Links, defining a continuous path
		 * that routes Component Exchanges between components that are not linked by a single Physical Link.
		 * A Physical Path can reuse other Physical Paths: involvedLinksAndPaths references Physical Links and Physical
		 * Paths, in the order of the path.
		 * Component Exchanges are allocated to a Physical Path with ComponentExchangeAllocation usages. */
		ref involvedLinksAndPaths: ArcadiaElement [*] ordered;
	}

	allocation def ComponentExchangeAllocation :> ArcadiaElement {
		private doc /* A generic Arcadia Component Exchange Allocation: a Component Exchange is carried by a Physical Link or by a
		 * Physical Path (physicalSupport).
		 * It is owned by the Physical Link or the Physical Path, and is written
		 * 'allocation : ComponentExchangeAllocation allocate <component exchange> to self;'. */
		end componentExchange : ComponentExchange;
		end physicalSupport : ArcadiaElement;
	}

    port def ComponentPort :> ArcadiaElement {
		private doc /* A generic Arcadia Component Port, used across all Arcadia engineering perspectives.
		 * The direction of the port is given by its directed features. A port has one directed feature for each Exchange Item
		 * that goes through it: 'out item <name> : <exchange item> [0..*];' or 'in item <name> : <exchange item> [0..*];'.
		 * A port that carries no Exchange Item yet has 'out [0..*] : ExchangeItem;' for an output port,
		 * 'in [0..*] : ExchangeItem;' for an input port, both for a bidirectional port. */
		ref item allocatedFunctionPorts: ExchangeItem [*];
		ref item providedInterfaces: Interface [*];
		ref item requiredInterfaces: Interface [*];
    }

    interface def ComponentExchange :> ArcadiaElement {
    	private doc /* A generic Component Exchange, used across all Arcadia engineering perspectives.
    	 * Functional Exchanges are allocated to a Component Exchange with ExchangeAllocation usages
    	 * (see ExchangeAllocation); the list of allocated Functional Exchanges is derived by tooling.
    	 * The Exchange Items conveyed by a Component Exchange are given by the flows it owns, one for each Exchange Item,
    	 * between the directed features of its two ports: 'flow of <exchange item> from cp1.<feature> to cp2.<feature>;'. */
        end cp1 : ComponentPort;
        end cp2 : ComponentPort;
    }

	action def Function :> ArcadiaElement {
	    private doc /* A  generic Arcadia Function, used across all Arcadia engineering perspectives. */
    }

    action def FunctionalChain :> ArcadiaElement  {
        private doc /*  A  generic Arcadia Functional Chain, used across all Arcadia engineering perspectives. */
        ref involvedFunctionalExchanges: FunctionalExchange[*];
        perform action involvedFunctions: Function[*];
        perform action referencedFunctionalChains: FunctionalChain[*];
    }

	flow def FunctionalExchange :> ArcadiaElement{
	    private doc /* A generic Arcadia Functional Exchange, used across all Arcadia engineering perspectives. */
		ref item :>> payload : ExchangeItem [*];
		end source : Function;
		end target : Function;
	}

    allocation def ExchangeAllocation :> ArcadiaElement {
	    private doc /* A generic Arcadia Exchange Allocation, used across all Arcadia engineering perspectives.
	     * An Exchange Allocation is owned by the Component Exchange it allocates to, and is written
	     * 'allocation : ExchangeAllocation allocate <functional exchange> to self;'. */
        end functionalExchange : FunctionalExchange;
        end componentExchange : ComponentExchange;
    }

    allocation def Realization :> ArcadiaElement {
	    private doc /* A generic Arcadia Realization, used across all Arcadia engineering perspectives and for all kinds of
	     * Arcadia elements: an element (realizing) realizes an element of the previous engineering perspective (realized).
	     * A Realization is owned by the realizing element, and is written
	     * 'allocation : Realization allocate <realized element> to self;'.
	     * The 'realizes' and 'is realized by' navigations are derived by tooling and are not stored. */
        end realized : ArcadiaElement;
        end realizing : ArcadiaElement;
    }

	item def ExchangeItem :> ArcadiaElement{
		private doc /* A generic Arcadia ExchangeItem, used across all Arcadia engineering perspectives.
		 * An Exchange Item of a model is an item definition that specializes ExchangeItem:
		 * 'item def <name> :> ExchangeItem;'. */
	}

	item def Interface :> ArcadiaElement {
		private doc /* A generic Arcadia Interface, used across all Arcadia engineering perspectives: a set of Exchange Items
		 * that Component Ports provide or require (see providedInterfaces and requiredInterfaces of ComponentPort). */
		ref item exchangeItems: ExchangeItem [*];
	}

	occurrence def Capability :> ArcadiaElement {
	    private doc /* A generic Arcadia Capability, used across all Arcadia engineering perspectives. */
		ref action involvedFunctions: Function[*];
		ref action involvedFunctionalChains: FunctionalChain[*];
		ref part involvedComponents: Component[*];
		ref occurrence includedCapabilities: Capability[*];
	}

 	occurrence def Mission :> ArcadiaElement {
	    private doc /* A generic Arcadia Mission, used across all Arcadia engineering perspectives. */
		ref part involvedComponents: Component[*];
		ref occurrence exploitedCapabilities: Capability[*];
	}

	// Arcadia view definitions: one view definition per Capella diagram kind. The name is the diagram name displayed
	// in Capella, the short name is the Capella acronym. Each one specializes the closest standard view definition,
	// so that a tool which does not know Arcadia still sees a standard view. An Arcadia diagram is represented by a view
	// usage typed by one of them: view 'My diagram name' : LAB { expose ...; }
	// Not included: "Modes and States" (deprecated in Capella).
	// Operational Analysis
	view def <OEBD> 'Operational Entity Breakdown' :> GeneralView;
	view def <OAIB> 'Operational Activity Interaction Blank' :> ActionFlowView;
	view def <OAB> 'Operational Architecture Blank' :> InterconnectionView;
	view def <OABD> 'Operational Activity Breakdown' :> GeneralView;
	view def <ORB> 'Operational Role Blank' :> GeneralView;
	view def <OES> 'Entity Scenario' :> SequenceView;
	view def <OAS> 'Activity Scenario' :> SequenceView;
	view def <OPD> 'Operational Process Description' :> ActionFlowView;
	view def <OCB> 'Operational Capabilities Blank' :> GeneralView;
	view def <COC> 'Contextual Operational Capability' :> GeneralView;

	// System Analysis
	view def <CM> 'Contextual Mission' :> GeneralView;
	view def <MB> 'Missions Blank' :> GeneralView;
	view def <CC> 'Contextual Capability' :> GeneralView;
	view def <MCB> 'Missions Capabilities Blank' :> GeneralView;
	view def <SFBD> 'System Function Breakdown' :> GeneralView;
	view def <SDFB> 'System Data Flow Blank' :> ActionFlowView;
	view def <SAB> 'System Architecture Blank' :> InterconnectionView;
	view def <CSA> 'Contextual System Actors' :> GeneralView;

	// Logical Architecture
	view def <LCBD> 'Logical Component Breakdown' :> GeneralView;
	view def <LFBD> 'Logical Function Breakdown' :> GeneralView;
	view def <LDFB> 'Logical Data Flow Blank' :> ActionFlowView;
	view def <LAB> 'Logical Architecture Blank' :> InterconnectionView;
	view def <CRR> 'Capability Realization Refinement' :> GeneralView;

	// Physical Architecture
	view def <PFBD> 'Physical Function Breakdown' :> GeneralView;
	view def <PDFB> 'Physical Data Flow Blank' :> ActionFlowView;
	view def <PCBD> 'Physical Component Breakdown' :> GeneralView;
	view def <PAB> 'Physical Architecture Blank' :> InterconnectionView;
	view def <PPD> 'Physical Path Description' :> InterconnectionView;

	// EPBS
	view def <EAB> 'EPBS Architecture Blank' :> InterconnectionView;
	view def <CIBD> 'Configuration Items Breakdown' :> GeneralView;

	// Common to several perspectives
	view def <MSM> 'Mode State Machine' :> StateTransitionView;
	view def <CDB> 'Class Diagram Blank' :> GeneralView;
	view def <CA> 'Capella Architecture' :> GeneralView;
	view def <IDB> 'Interfaces Diagram Blank' :> GeneralView;
	view def <ID> 'Interface Diagram' :> GeneralView;
	view def <CDI> 'Contextual Component Detailed Interfaces' :> GeneralView;
	view def <CEI> 'Contextual Component External Interfaces' :> GeneralView;
	view def <CII> 'Contextual Component Internal Interfaces' :> GeneralView;
	view def <CRB> 'Capability Realization Blank' :> GeneralView;
	view def <CRI> 'Contextual Capability Realization Involvement' :> GeneralView;
	view def <PD> 'Package Dependencies' :> GeneralView;
	view def <IS> 'Interface Scenario' :> SequenceView;
	view def <ES> 'Exchange Scenario' :> SequenceView;
	view def <FS> 'Function Scenario' :> SequenceView;
	view def <FCD> 'Functional Chain Description' :> ActionFlowView;

	// Matrices (the Capella cross tables): a single view definition for all of them, without short name (Capella gives none)
	view def 'Matrix' :> GridView;

}

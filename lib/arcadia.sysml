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
    private doc /* Version 0.4.0 */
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
		private doc /* A generic Arcadia component, used across all Arcadia engineering perspectives (in the EPBS, as a ConfigurationItem). */
    	attribute isActor : Boolean default false;
    	attribute isHuman : Boolean default false;
    	alias allocatedFunctions for performedActions;
		alias subComponents for subparts;
	}

	part def NodeComponent :> Component {
		private doc /* A Physical Architecture component of Node nature: a physical platform that hosts deployed components,
		 * Behavior Components or Node Components (see Deployment). An actor of the Physical Architecture is a Node Component or a Behavior Component. */
	}

	part def BehaviorComponent :> Component {
		private doc /* A Physical Architecture component of Behavior nature: it carries allocated functions and component exchanges,
		 * and is deployed on a Node Component, not contained in it (see Deployment). This also applies to the actors of the Physical Architecture that are Behavior Components. */
	}

	part def ConfigurationItem :> Component {
		private doc /* An EPBS configuration item: a part of the system to acquire, or to design and produce, in as many copies
		 * as the Physical Architecture requires, and assembled with other items to make each copy of the system.
		 * The configuration items form the product breakdown: a configuration item contains the usages of its own items,
		 * with their number of copies as multiplicity. An item used in several places of the tree is a part definition that
		 * specializes ConfigurationItem, and each place a usage of it. The identifier of a configuration item is its short name.
		 * A configuration item realizes physical components, physical links and physical ports:
		 * 'allocation : Realization allocate <physical element> to self;'. */
		attribute kind : ConfigurationItemKind [0..1];
	}

	enum def ConfigurationItemKind {
		private doc /* The kind of a configuration item. */
		enum SystemCI;
		enum PrimeItemCI;
		enum HWCI;
		enum CSCI;
		enum InterfaceCI;
		enum COTSCI;
		enum NDICI;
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
		 * The Component Ports of the hosted components that are accessible through it are allocated to it
		 * with ComponentPortAllocation usages. */
	}

	allocation def ComponentPortAllocation :> ArcadiaElement {
		private doc /* A generic Arcadia allocation of a component port to a physical port: the Component Port of a hosted component
		 * is accessible through this Physical Port of its hosting component.
		 * It is owned by the component that owns the physical port, as a port cannot own an allocation, and is written
		 * 'allocation : ComponentPortAllocation allocate <hosted component>.<component port> to <physical port>;'.
		 * The component ports allocated to a physical port are derived by tooling from these allocations. */
		end componentPort : ComponentPort;
		end physicalPort : PhysicalPort;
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
		private doc /* A generic Arcadia Component Port, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
		 * The direction of the port is given by its directed features. A port has one directed feature for each Exchange Item
		 * that goes through it: 'out item <name> : <exchange item> [0..*];' or 'in item <name> : <exchange item> [0..*];'.
		 * A direction of the port that no Exchange Item covers yet has a generic feature: 'out [0..*] : ExchangeItem;'
		 * for an output port, 'in [0..*] : ExchangeItem;' for an input port, both for a bidirectional port. */
		ref item providedInterfaces: Interface [*];
		ref item requiredInterfaces: Interface [*];
    }

	allocation def FunctionPortAllocation :> ArcadiaElement {
		private doc /* A generic Arcadia allocation of a function port to a component port: what goes through the function port
		 * of a function performed by a component goes through this port of the component.
		 * It is owned by the component that owns the component port, as a port cannot own an allocation, and is written
		 * 'allocation : FunctionPortAllocation allocate <performed function>.<function port> to <component port>;'.
		 * The function ports allocated to a component port are derived by tooling from these allocations. */
		end functionPort : ExchangeItem;
		end componentPort : ComponentPort;
	}

    interface def ComponentExchange :> ArcadiaElement {
    	private doc /* A generic Component Exchange, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
    	 * Functional Exchanges are allocated to a Component Exchange with ExchangeAllocation usages
    	 * (see ExchangeAllocation); the list of allocated Functional Exchanges is derived by tooling.
    	 * The Exchange Items conveyed by a Component Exchange are given by the flows it owns, one for each Exchange Item,
    	 * between the directed features of its two ports: 'flow of <exchange item> from cp1.<feature> to cp2.<feature>;'. */
        end cp1 : ComponentPort;
        end cp2 : ComponentPort;
    }

	action def Function :> ArcadiaElement {
	    private doc /* A  generic Arcadia Function, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS). */
    }

	// Dataflow control functions: functions whose only role is to govern how exchange items are routed between
	// source functions and destination functions. A function that processes or modifies exchange items is a plain Function.

	action def DuplicateFunction :> Function {
		private doc /* Sends the exchange items received from one source to all its destinations, at the same time. */
	}

	action def SplitFunction :> Function {
		private doc /* Sends a different part of the exchange items received from one source to each of its destinations, at the same time. */
	}

	action def RouteFunction :> Function {
		private doc /* Sends the exchange items received from one source, or a part of them, to one destination chosen among several, usually according to a condition. */
	}

	action def GatherFunction :> Function {
		private doc /* Combines the exchange items received from several sources into a single exchange item, sent to its destination. */
	}

	action def SelectFunction :> Function {
		private doc /* Forwards to its destination the exchange items of one source chosen among several, usually according to a condition. */
	}

    action def FunctionalChain :> ArcadiaElement  {
        private doc /*  A  generic Arcadia Functional Chain, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS). */
        ref involvedFunctionalExchanges: FunctionalExchange[*];
        perform action involvedFunctions: Function[*];
        perform action referencedFunctionalChains: FunctionalChain[*];
    }

	action def Scenario :> ArcadiaElement {
		private doc /* A generic Arcadia Scenario, used across all Arcadia engineering perspectives and for all kinds of scenarios
		 * (functional exchanges or behavioral exchanges between components, interfaces, functions, operational entities,
		 * operational activities): the time-ordered flow of exchanges between components or between functions,
		 * in the context of a capability. A scenario is owned by its capability. */
	}

	flow def FunctionalExchange :> ArcadiaElement{
	    private doc /* A generic Arcadia Functional Exchange, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS). */
		ref item :>> payload : ExchangeItem [*];
		end source : Function;
		end target : Function;
	}

	metadata def ExchangeCategory {
		private doc /* A named group of exchanges (functional exchanges, component exchanges or physical links), used to show them
		 * as a single link in synthetic views. A category is written as a named annotation that lists its exchanges:
		 * 'metadata <name> : ExchangeCategory about <exchange>, <exchange>;'. */
		:> annotatedElement : SysML::FlowUsage;
		:> annotatedElement : SysML::InterfaceUsage;
	}

    allocation def ExchangeAllocation :> ArcadiaElement {
	    private doc /* A generic Arcadia Exchange Allocation, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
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
	     * The 'realizes' and 'is realized by' navigations are derived by tooling and are not stored.
	     * The ends are not typed: a Realization also links elements that are not Arcadia elements of the library, such as
	     * the modes and states of a machine (see the MS section of the mapping). Checking that the two ends are of the
	     * same kind is left to tooling; a configuration item is the exception: it realizes physical components,
	     * physical links and physical ports. */
        end realized;
        end realizing;
    }

	metadata def <modes> ModeMachine {
		private doc /* Marks a machine of modes: the states of the machine are Arcadia modes, behaviors expected and chosen by the system
		 * (the transitions are triggered by a decision). Written '#modes exhibit state <name> [1] { ... }'.
		 * A machine holds modes only, or states only, never both. */
		:> annotatedElement : SysML::StateUsage;
	}

	metadata def <undergoneStates> StateMachine {
		private doc /* Marks a machine of states: the states of the machine are Arcadia states, behaviors undergone by the system
		 * (imposed by the environment, or by a change of the system itself). Written '#undergoneStates exhibit state <name> [1] { ... }'.
		 * A machine holds states only, or modes only, never both. */
		:> annotatedElement : SysML::StateUsage;
	}

	item def ExchangeItem :> ArcadiaElement{
		private doc /* A generic Arcadia ExchangeItem, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS).
		 * An Exchange Item of a model is an item definition that specializes ExchangeItem:
		 * 'item def <name> :> ExchangeItem;'. */
	}

	item def Interface :> ArcadiaElement {
		private doc /* A generic Arcadia Interface, used across all Arcadia engineering perspectives: a set of Exchange Items
		 * that Component Ports provide or require (see providedInterfaces and requiredInterfaces of ComponentPort). */
		ref item exchangeItems: ExchangeItem [*];
	}

	abstract flow def ExchangeMechanism :> Flows::Flow {
		private doc /* The exchange mechanism of an exchange: the way it conveys its Exchange Item.
		 * A Functional Exchange, or a flow owned by a Component Exchange, states its exchange mechanism with a second type,
		 * one of the four definitions below:
		 * 'flow <name> : FunctionalExchange, EventMechanism from <port> to <port> { ref item :>> payload : <exchange item> [*]; }'.
		 * An exchange that is typed by none of them has no exchange mechanism.
		 * The settings of a mechanism are not a complete specification of the communication protocol. */
	}

	flow def FlowMechanism :> ExchangeMechanism {
		private doc /* The Flow exchange mechanism: in the method, a continuous supply of the Exchange Item.
		 * The transfer is not instantaneous: it may take time. */
		attribute :>> isInstant = false;
	}

	flow def EventMechanism :> ExchangeMechanism {
		private doc /* The Event exchange mechanism: in the method, asynchronous information that is taken into account rapidly.
		 * The transfer is instantaneous; this says nothing of the time the target takes to process the Exchange Item. */
		attribute :>> isInstant = true;
	}

	flow def OperationMechanism :> ExchangeMechanism {
		private doc /* The Operation exchange mechanism: a sporadic supply of data, with returned data.
		 * The elements of the Exchange Item are parameters, with a direction. The exchange goes from the caller to the
		 * component or function that executes the operation; the returned data is not carried by this transfer.
		 * The transfer is not instantaneous: it may take time. */
		attribute :>> isInstant = false;
	}

	flow def SharedDataMechanism :> ExchangeMechanism {
		private doc /* The Shared Data exchange mechanism: data that is read or written without regard to its producers
		 * and consumers, in the method. The transfer does not remove the Exchange Item from the source, and it may start
		 * after the Exchange Item is available at the source. These settings specify neither an independent copy nor a
		 * complete read and write protocol. The transfer is not instantaneous. */
		attribute :>> isInstant = false;
		attribute :>> isMove = false;
		attribute :>> isPush = false;
	}

	occurrence def Capability :> ArcadiaElement {
	    private doc /* A generic Arcadia Capability, used across all Arcadia engineering perspectives. */
		ref action involvedFunctions: Function[*];
		ref action involvedFunctionalChains: FunctionalChain[*];
		ref part involvedComponents: Component[*];
		ref occurrence includedCapabilities: Capability[*];
	}

 	occurrence def Mission :> ArcadiaElement {
	    private doc /* A generic Arcadia Mission, used in the Operational Analysis, the System Analysis and the Logical and Physical Architectures (not in the EPBS). */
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

within IDEAS.Airflow.Multizone.Validation;
model CrackOrOperableDoorFlowDirection
  "Validation of the mass flow rates per direction of the crack or operable door models"
  extends Modelica.Icons.Example;

  package Medium = IDEAS.Media.Air "Medium model";

  parameter Modelica.Units.SI.Area A_q50=10
    "Surface area for the leakage computation of the crack";
  parameter Real q50(unit="m3/(h.m2)")=3
    "Surface air tightness of the crack";
  parameter Modelica.Units.SI.PressureDifference dp_nominal(displayUnit="Pa")=50
    "Pressure difference at which q50 is defined";
  parameter Modelica.Units.SI.MassFlowRate m50_flow=q50*A_q50/3600*rho_default
    "Mass flow rate through the crack at dp_nominal";
  parameter Real tolCra=1e-3
    "Accepted deviation of the crack flows, relative to m50_flow";
  parameter Modelica.Units.SI.MassFlowRate tolDoo=1e-8
    "Accepted deviation of the door flows";

  Modelica.Units.SI.PressureDifference dp(displayUnit="Pa") = pA.y - Medium.p_default
    "Pressure difference over the crack from side A to side B";
  Modelica.Units.SI.MassFlowRate mABExp_flow=
    m50_flow*(noEvent(max(dp, 0))/dp_nominal)^cra.mClo
    "Expected mass flow rate through the crack from side A to side B";
  Modelica.Units.SI.MassFlowRate mBAExp_flow=
    m50_flow*(noEvent(max(-dp, 0))/dp_nominal)^cra.mClo
    "Expected mass flow rate through the crack from side B to side A";
  Real errCra = max(abs(cra.mAB_flow - mABExp_flow), abs(cra.mBA_flow - mBAExp_flow))/m50_flow
    "Deviation of the crack flows from the expected values, relative to m50_flow";
  Modelica.Units.SI.MassFlowRate errDoo=
    max(abs(dooFix.mAB_flow - dooFix.doo.mAB_flow), abs(dooFix.mBA_flow - dooFix.doo.mBA_flow))
    "Deviation of the door flows from the flows of the door element";

  IDEAS.Airflow.Multizone.CrackOrOperableDoor cra(
    redeclare package Medium = Medium,
    interZonalAirFlowType=IDEAS.BoundaryConditions.Types.InterZonalAirFlow.TwoPorts,
    A_q50=A_q50,
    q50=q50)
    "Crack with two flow paths and a pressure difference that changes sign"
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  IDEAS.Airflow.Multizone.CrackOrOperableFixedDoor dooFix(
    redeclare package Medium = Medium,
    interZonalAirFlowType=IDEAS.BoundaryConditions.Types.InterZonalAirFlow.TwoPorts,
    A_q50=A_q50,
    q50=q50,
    wOpe=0.9,
    hOpe=2.1,
    hA=dooFix.hOpe/2,
    hB=dooFix.hOpe/2,
    useDoor=true,
    use_y=false)
    "Open door with counterflow due to a temperature difference"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  IDEAS.Fluid.Sources.Boundary_pT bouA(
    redeclare package Medium = Medium,
    use_p_in=true,
    nPorts=2)
    "Boundary condition at side A of the crack"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  IDEAS.Fluid.Sources.Boundary_pT bouB(
    redeclare package Medium = Medium,
    nPorts=2)
    "Boundary condition at side B of the crack"
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  IDEAS.Fluid.Sources.Boundary_pT bouWar(
    redeclare package Medium = Medium,
    T=303.15,
    nPorts=2)
    "Warm boundary condition at side A of the door"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  IDEAS.Fluid.Sources.Boundary_pT bouCol(
    redeclare package Medium = Medium,
    T=283.15,
    nPorts=2)
    "Cold boundary condition at side B of the door"
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  Modelica.Blocks.Sources.Ramp pA(
    height=-2*dp_nominal,
    duration=1,
    offset=Medium.p_default + dp_nominal)
    "Pressure at side A of the crack"
    annotation (Placement(transformation(extent={{-100,38},{-80,58}})));

protected
  final parameter Medium.ThermodynamicState state_default=Medium.setState_pTX(
    T=Medium.T_default,
    p=Medium.p_default,
    X=Medium.X_default[1:Medium.nXi])
    "Medium state at default values";
  final parameter Modelica.Units.SI.Density rho_default=Medium.density(state=state_default)
    "Medium default density";

equation
  assert(errCra < tolCra,
    "Flows per direction of the crack deviate from the power law: errCra = " + String(errCra));
  assert(errDoo < tolDoo,
    "Flows per direction of the door deviate from the door element: errDoo = " + String(errDoo));
  assert(dooFix.mAB_flow > 0.01 and dooFix.mBA_flow > 0.01,
    "The door has no counterflow, which this validation requires.");

  connect(pA.y, bouA.p_in)
    annotation (Line(points={{-79,48},{-62,48}}, color={0,0,127}));
  connect(bouA.ports[1], cra.port_a1)
    annotation (Line(points={{-40,39},{-26,39},{-26,46},{-10,46}}, color={0,127,255}));
  connect(bouA.ports[2], cra.port_b2)
    annotation (Line(points={{-40,41},{-26,41},{-26,34},{-10,34}}, color={0,127,255}));
  connect(cra.port_b1, bouB.ports[1])
    annotation (Line(points={{10,46},{26,46},{26,39},{40,39}}, color={0,127,255}));
  connect(cra.port_a2, bouB.ports[2])
    annotation (Line(points={{10,34},{26,34},{26,41},{40,41}}, color={0,127,255}));
  connect(bouWar.ports[1], dooFix.port_a1)
    annotation (Line(points={{-40,-41},{-26,-41},{-26,-34},{-10,-34}}, color={0,127,255}));
  connect(bouWar.ports[2], dooFix.port_b2)
    annotation (Line(points={{-40,-39},{-26,-39},{-26,-46},{-10,-46}}, color={0,127,255}));
  connect(dooFix.port_b1, bouCol.ports[1])
    annotation (Line(points={{10,-34},{26,-34},{26,-41},{40,-41}}, color={0,127,255}));
  connect(dooFix.port_a2, bouCol.ports[2])
    annotation (Line(points={{10,-46},{26,-46},{26,-39},{40,-39}}, color={0,127,255}));

  annotation (
    experiment(
      StopTime=1,
      Interval=0.01,
      Tolerance=1e-06),
    __Dymola_Commands(file="modelica://IDEAS/Resources/Scripts/Dymola/Airflow/Multizone/Validation/CrackOrOperableDoorFlowDirection.mos"
        "Simulate and plot"),
    Documentation(info="<html>
<p>
This model validates the mass flow rates per direction, <code>mAB_flow</code> and <code>mBA_flow</code>, of
<a href=\"modelica://IDEAS.Airflow.Multizone.CrackOrOperableDoor\">IDEAS.Airflow.Multizone.CrackOrOperableDoor</a> and
<a href=\"modelica://IDEAS.Airflow.Multizone.CrackOrOperableFixedDoor\">IDEAS.Airflow.Multizone.CrackOrOperableFixedDoor</a>.
</p>
<h4>Crack</h4>
<p>
The crack <code>cra</code> has two flow paths at the same height and no temperature difference.
The pressure difference over it changes linearly from <i>50</i> Pa to <i>-50</i> Pa.
Both flow paths then carry half of the flow in the same direction, so the flow in one direction
must equal the power law of the whole surface,
</p>
<p align=\"center\" style=\"font-style:italic;\">
m = q<sub>50</sub> A<sub>q50</sub> &rho; &frasl; 3600 (&Delta;p &frasl; 50)<sup>m<sub>Clo</sub></sup>,
</p>
<p>
and the flow in the other direction must be zero.
The accepted deviation is 0.1 % of the flow at <i>50</i> Pa.
It covers the difference between the actual and the default air density,
which is 0.05 % at a pressure difference of <i>50</i> Pa,
and the regularisation of the power law around zero pressure difference.
</p>
<h4>Open door</h4>
<p>
The door <code>dooFix</code> separates warm and cold air at equal pressure at half the door height,
which causes counterflow.
The flows per direction must equal the flows <code>mAB_flow</code> and <code>mBA_flow</code>
that the door element <code>doo</code> reports itself, and both must be larger than zero.
</p>
<p>
The model stops with an error when one of these conditions is not met.
</p>
</html>", revisions="<html>
<ul>
<li>
December 3, 2026, by Klaas De Jonge:<br/>
First implementation.
</li>
</ul>
</html>"));
end CrackOrOperableDoorFlowDirection;

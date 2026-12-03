within IDEAS.Buildings.Validation.Tests;
model OutdoorAirInflow
  "Check of the building level outdoor air inflow outputs for interzonalAirFlowType=TwoPorts"
  extends IDEAS.Buildings.Validation.Tests.n50Test2TwoPort(
    disableAssert=true,
    window(
      use_trickle_vent=true,
      m_flow_nominal=0.005,
      dp_nominal=2));

  parameter Real tol=1e-4 "Accepted relative deviation";

  Modelica.Units.SI.MassFlowRate mWinInExp_flow=
    window.q50_internal*window.A*window.nWin/3600*rho_default
    "Expected mass flow rate of outdoor air entering through the windows at 50 Pa";
  Modelica.Units.SI.MassFlowRate mWalInExp_flow=
    (zone.n50*zone.V + zone1.n50*zone1.V)/3600*rho_default - mWinInExp_flow
    "Expected mass flow rate of outdoor air entering through the outer walls at 50 Pa";
  Modelica.Units.SI.MassFlowRate mTriVenInExp_flow=
    window.nWin*window.m_flow_nominal
    "Expected mass flow rate of outdoor air entering through the trickle vents at 50 Pa";

  Real errWin = abs(sim.mWinIn_flow - mWinInExp_flow)/mWinInExp_flow
    "Relative deviation of the inflow through the windows";
  Real errWal = abs(sim.mWalIn_flow - mWalInExp_flow)/mWalInExp_flow
    "Relative deviation of the inflow through the outer walls";
  Real errTriVen = abs(sim.mTriVenIn_flow - mTriVenInExp_flow)/mTriVenInExp_flow
    "Relative deviation of the inflow through the trickle vents";
  Real errSum=
    abs(sim.mWinIn_flow + sim.mWalIn_flow + sim.mTriVenIn_flow - sum(bou.ports.m_flow))/
    (mWinInExp_flow + mWalInExp_flow + mTriVenInExp_flow)
    "Deviation between the total inflow and the air extracted from the zones, relative to the expected total inflow";

equation
  assert(errWin < tol or time < 2,
    "Outdoor air inflow through the windows deviates from the expected value: errWin = " + String(errWin));
  assert(errWal < tol or time < 2,
    "Outdoor air inflow through the outer walls deviates from the expected value: errWal = " + String(errWal));
  assert(errTriVen < tol or time < 2,
    "Outdoor air inflow through the trickle vents deviates from the expected value: errTriVen = " + String(errTriVen));
  assert(errSum < tol or time < 2,
    "Total outdoor air inflow deviates from the air extracted from the zones: errSum = " + String(errSum));

  annotation (
    experiment(
      StopTime=3,
      Interval=0.01,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    __Dymola_Commands(file="modelica://IDEAS/Resources/Scripts/Dymola/Buildings/Validation/Tests/OutdoorAirInflow.mos"
        "Simulate and plot"),
    Documentation(info="<html>
<p>
This model checks the outputs <code>mWinIn_flow</code>, <code>mWalIn_flow</code> and <code>mTriVenIn_flow</code> of the
<a href=\"modelica://IDEAS.BoundaryConditions.SimInfoManager\">IDEAS.BoundaryConditions.SimInfoManager</a>,
which are the mass flow rates of outdoor air that enter the building
through all windows, all outer walls and all trickle vents.
</p>
<p>
It extends
<a href=\"modelica://IDEAS.Buildings.Validation.Tests.n50Test2TwoPort\">IDEAS.Buildings.Validation.Tests.n50Test2TwoPort</a>,
in which two zones are brought to a pressure of <i>50</i> Pa below the outdoor pressure, without wind.
A trickle vent is added to the window, which represents two identical windows (<code>nWin=2</code>).
At <i>50</i> Pa, outdoor air enters through every surface, so that the expected values follow from the parameters:
</p>
<ul>
<li>
through the windows, the <i>q50</i> value of the window times its area and <code>nWin</code>;
</li>
<li>
through the outer walls, the sum of the <i>n50</i> values of the zones times their volumes,
minus the flow through the windows;
</li>
<li>
through the trickle vents, <code>nWin</code> times the nominal mass flow rate,
to which the self regulating trickle vent limits its flow;
</li>
<li>
the sum of the three outputs equals the air that is extracted from the two zones.
</li>
</ul>
<p>
From the moment the pressure difference is reached, at <i>2</i> s,
the model stops with an error when one of these deviates by more than 0.01 %.
This margin covers the difference between the actual and the default air density,
which varies with the height of the flow paths.
</p>
</html>", revisions="<html>
<ul>
<li>
December 3, 2026, by Klaas De Jonge:<br/>
First implementation.
</li>
</ul>
</html>"));
end OutdoorAirInflow;

within IDEAS.Buildings.Components.Interfaces;
connector AreaPort "Port for summing wall surface areas and outdoor air inflows"
  Modelica.Units.SI.Area A_tot "Total Area";
  flow Modelica.Units.SI.Area A "Area";

  Modelica.Units.SI.Area A_def_tot "Total area with default assignment";
  flow Modelica.Units.SI.Area A_def "Area with default assignment";

  Real V50_cust( unit="m3/h") "Total custom assigned v50 value";
  flow Real v50( unit="m3/h")  "Custom assigned v50 value";

  Modelica.Units.SI.MassFlowRate mWinIn_flow_tot
    "Total mass flow rate of outdoor air entering through windows";
  flow Modelica.Units.SI.MassFlowRate mWinIn_flow
    "Mass flow rate of outdoor air entering through a window";

  Modelica.Units.SI.MassFlowRate mWalIn_flow_tot
    "Total mass flow rate of outdoor air entering through outer walls";
  flow Modelica.Units.SI.MassFlowRate mWalIn_flow
    "Mass flow rate of outdoor air entering through an outer wall";

  Modelica.Units.SI.MassFlowRate mTriVenIn_flow_tot
    "Total mass flow rate of outdoor air entering through trickle vents";
  flow Modelica.Units.SI.MassFlowRate mTriVenIn_flow
    "Mass flow rate of outdoor air entering through a trickle vent";

  annotation (Documentation(info="<html>
<p>
Connector that is used to sum a quantity over all surfaces of a building.
Each surface sets the flow variable of a pair, and the
<a href=\"modelica://IDEAS.BoundaryConditions.SimInfoManager\">IDEAS.BoundaryConditions.SimInfoManager</a>
sets the corresponding total equal to the sum of these flow variables.
This is used for the surface areas, the custom <i>v50</i> values and
the mass flow rates of outdoor air that enter through windows, outer walls and trickle vents.
</p>
</html>", revisions="<html>
<ul>
<li>
December 3, 2026, by Klaas De Jonge:<br/>
Added <code>mWinIn_flow</code>, <code>mWalIn_flow</code> and <code>mTriVenIn_flow</code>
with their totals for summing the outdoor air inflow
through windows, outer walls and trickle vents.
</li>
</ul>
</html>"));
end AreaPort;

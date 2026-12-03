within IDEAS.Buildings.Components.Interfaces;
model SetArea "Block for communicating the surface area of the surface to the SimInfoManager"
  extends Modelica.Blocks.Icons.Block;
  parameter Modelica.Units.SI.Area A "Surface area";
  parameter Boolean use_custom_q50
    "Custom q50 value";
  IDEAS.Buildings.Components.Interfaces.AreaPort areaPort
    "Port for communicating surface area"
     annotation (Placement(transformation(extent={{-10,-110},{10,-90}})));
  Modelica.Blocks.Interfaces.RealInput v50
    "v50 value"
     annotation (Placement(transformation(extent={{-126,48},{-86,88}})));
  Modelica.Blocks.Interfaces.BooleanInput use_custom_n50
    "Is the zones n50 custom?"
     annotation (Placement(transformation(extent={{-126,-30},{-86,10}})));
  input Modelica.Units.SI.MassFlowRate mWinIn_flow = 0
    "Mass flow rate of outdoor air entering through the surface, only to be set by windows";
  input Modelica.Units.SI.MassFlowRate mWalIn_flow = 0
    "Mass flow rate of outdoor air entering through the surface, only to be set by outer walls";
  input Modelica.Units.SI.MassFlowRate mTriVenIn_flow = 0
    "Mass flow rate of outdoor air entering through the trickle vent of the surface";

protected
  parameter Real v50_custom(unit="m3/h",fixed=false)
    "v50 if flow is custom, else 0";
  parameter Modelica.Units.SI.Area A_def_q50=if use_custom_q50 then 0 else A;

initial equation
  if not use_custom_q50 and not use_custom_n50 then
    v50_custom=0;
  else
    v50_custom=v50;
  end if;


equation
  areaPort.A = A;
  areaPort.A_def = (if use_custom_n50 then 0 else A_def_q50); // if surface is not custom, then the area is communicated, else 0
  areaPort.v50 = v50_custom;
  areaPort.mWinIn_flow = mWinIn_flow;
  areaPort.mWalIn_flow = mWalIn_flow;
  areaPort.mTriVenIn_flow = mTriVenIn_flow;

  annotation (Documentation(info="<html>
<p>
Block that communicates the surface area, the custom <i>v50</i> value and
the mass flow rate of outdoor air entering through the surface to the
<a href=\"modelica://IDEAS.BoundaryConditions.SimInfoManager\">IDEAS.BoundaryConditions.SimInfoManager</a>,
which sums them over all surfaces.
</p>
</html>", revisions="<html>
<ul>
<li>
December 3, 2026, by Klaas De Jonge:<br/>
Added inputs <code>mWinIn_flow</code>, <code>mWalIn_flow</code> and <code>mTriVenIn_flow</code>
for summing the outdoor air inflow through windows, outer walls and trickle vents.
</li>
</ul>
</html>"));
end SetArea;

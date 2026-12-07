Ballast_length = 0.035;
M_ballast = 1.739;
M_front_endcap = 1.673 + 1
M_thruster = 1.2 ;
volume_submarine = 0.0233276273705874; % slight approximation
M_drybox = 1.144 + 0.196;
M_pump = 0.26 ;% 12V pump
M_pitch_servo = 0.036;
M_yaw_servo = 0.068;
M_check_valve = 0.013;
M_solenoid = 0.139;
l_tubing_total = 3.048;
m_tubing_total = 0.69 ;
m_per_meter_tubing = m_tubing_total/l_tubing_total
g = 9.81; % gravitational acceleration on earth
density_water = 997;
c_d_endcaps = 0.47; % drag coefficient of a sphere
c_d_sub_body = 0.82; % drag coefficien1 of a long cylinder
A_c_endcap = 0.0133859177442;
A_c_sub_body = 0.126451;
%%

% defines the force on the submarine in the z axis m
function Zdotdot = findZdotdot(mass, velocity)
    g = 9.81; % gravitational acceleration on earth
    density_water = 997;
    gravity = mass * g;
    volume_submarine = 0.0233276273705874;
    c_d_endcaps = 0.47; % drag coefficient of a sphere
    c_d_sub_body = 0.82; % drag coefficient of a long cylinder
    A_c_endcap = 0.0133859177442;
    A_c_sub_body = 0.126451;
    buoyancy = density_water*-volume_submarine*g; % does not account for sub partially submerged
    endcap_drag = 0.5*c_d_endcaps*density_water*-velocity^2*A_c_endcap;
    body_drag = 0.5*c_d_sub_body*density_water*-velocity^2*A_c_sub_body;
    f_net = gravity + buoyancy + endcap_drag+body_drag;
    Zdotdot = f_net/mass;
end
%%

%%

function z_list = fixed_mass_path(z0, mass)
    % assume submarine to have a pitch angle of 0 degrees
    z_list = ones(10,1);
    v_of_z = 0;
    z_list(1,1) = z0;
    for i=2:10
        v_of_z = v_of_z + findZdotdot(mass,v_of_z);
        z_list(i,1) = z_list(i-1,1) + v_of_z;
    end
end

fixed_mass_path(2,25)
fixed_mass_path(2,23) % submarine starts floating --> something to fix
fixed_mass_path(2,23.2576444885) % neutral buoyancy

% Set path of changing masses:
mass_list = [23,25,26,27,28,29,30,29,22]
function z_list = changing_mass_path(z0, mass_list)
    z_list = ones(size(mass_list));
    v_of_z = 0;
    z_list(1,1) = z0;
    for i=2:size(mass_list,2)
        v_of_z = v_of_z + findZdotdot(mass_list(1,i),v_of_z);
        z_list(1,i) = z_list(1,i-1) + v_of_z;
    end
end
changing_mass_path(z0, mass_list)


% calculating change in mass due to solenoid
function dmdt = solenoid_on(z,sub_pressure)
    g = 9.81; % gravitational acceleration on earth
    density_water = 997;
    atm = 101325 % pascals
    A_c_tubing = 0.00202682991 % assuming 0.75 inch hole for the solenoid
    pressure_water = density_water * z * g + atm
    velocity_water_in = sqrt((pressure_water-sub_pressure+density_water*g*z)/(0.5*density_water))
    flow_in_water = A_c_tubing*velocity_water_in
    dmdt = flow_in_water*density_water
end
%%

% find pump flow rate changes in data sheet (flow rate, meter depth
% assuming atm in submarine, pressure loss between submarine and water
pump_flow_rate_per_depth = [2165.2/3600,0;1779.1/3600,10000;1022.1/3600,20000]
plot(pump_flow_rate_per_depth(:,2),pump_flow_rate_per_depth(:,1),'o')
% according to the line of best fit, flow rate drops by 1.588*10^-5 liters/s per pascal difference between inside
% and outside the submarine
function dmdt = pump_on(z,sub_pressure)
    g = 9.81; % gravitational acceleration on earth
    density_water = 997;
    atm = 101325 % pascals
    A_c_tubing = 0.00202682991 % assuming 0.75 inch hole for the solenoid
    pressure_water = density_water * z * g + atm
    flow_out_water = (sub_pressure-pressure_water)*0.001588*10^-5
    dmdt = flow_out_water*density_water
end
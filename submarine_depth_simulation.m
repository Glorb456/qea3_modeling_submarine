% All units are SI
p.Ballast_length = 0.035;
p.M_ballast = 1.739;
p.density_endcap_material = 320;
p.M_front_endcap = 320 * 0.001030 * 0.2;
p.M_back_endcap = 320 * 0.0009072 * 0.2;
p.M_thruster = 1.2;
p.volume_submarine = 0.0109748383508;
p.M_drybox = 1.144 + 0.196;
p.M_pump = 0.26;
p.M_pitch_servo = 0.036;
p.M_yaw_servo = 0.068;
p.M_check_valve = 0.013;
p.M_solenoid = 0.139;
p.l_tubing_total = 3.048;
p.m_tubing_total = 0.69;
p.m_per_meter_tubing = p.m_tubing_total / p.l_tubing_total;
p.g = 9.81;
p.density_water = 997;
p.c_d_endcaps = 0.47;
p.c_d_sub_body = 0.82;
p.A_c_endcap = 0.0133859177442;
p.A_c_sub_body = 0.126451;
p.atm = 101325;
p.A_c_tubing = 0.00202682991;

fixed_mass_path(2, 25, p)
fixed_mass_path(2, 23, p)
fixed_mass_path(2, 23.2576444885, p)

mass_list = [23, 25, 26, 27, 28, 29, 30, 29, 22];
changing_mass_path(2, mass_list, p)

pump_flow_rate_per_depth = [2165.2/3600, 0; ...
                            1779.1/3600, 10000; ...
                            1022.1/3600, 20000];
plot(pump_flow_rate_per_depth(:,2), pump_flow_rate_per_depth(:,1), 'o');

function Zdotdot = findZdotdot(mass, velocity, p)
    gravity = mass * p.g;
    buoyancy = -p.density_water * p.volume_submarine * p.g;

    endcap_drag = - 0.5 *sign(velocity)* p.c_d_endcaps * p.density_water * ...
        velocity^2 * p.A_c_endcap;
    body_drag = - 0.5 *sign(velocity)* p.c_d_sub_body * p.density_water * ...
        velocity^2 * p.A_c_sub_body;

    Zdotdot = (gravity + buoyancy + endcap_drag + body_drag) / mass;
end

function z_list = fixed_mass_path(z0, mass, p)
    z_list = zeros(1, 10);
    velocity = 0;
    z_list(1,1) = z0;
    % i = tenth of a second
    for i = 2:100
        velocity = velocity + findZdotdot(mass, velocity, p)/10;
        findZdotdot(mass, velocity, p);
        z_list(1,i) = z_list(1,i-1) + velocity;
        if z_list(1,i) <= 0
            z_list(1,i) = 0;
            break % ends loop if the submarine reaches the surface
        end
    end
end

function z_list = changing_mass_path(z0, mass_list, p)
    z_list = ones(size(mass_list));
    velocity = 0;
    z_list(1) = z0;

    for i = 2:numel(mass_list)
        velocity = velocity + findZdotdot(mass_list(i), velocity, p);
        z_list(i) = z_list(i-1) + velocity;
    end
end

function dmdt = solenoid_on(z, sub_pressure, p)
    pressure_water = p.density_water * z * p.g + p.atm;
    velocity_water_in = sqrt((pressure_water - sub_pressure + ...
        p.density_water * p.g * z) / (0.5 * p.density_water));
    flow_in_water = p.A_c_tubing * velocity_water_in;
    dmdt = flow_in_water * p.density_water;
end

function dmdt = pump_on(z, sub_pressure, p)
    pressure_water = p.density_water * z * p.g + p.atm;
    flow_out_water = (sub_pressure - pressure_water) * 0.001588e-5;
    dmdt = flow_out_water * p.density_water;
end


function z_list = z_path_prediction(z0, solenoid_and_pump_on_list, p)
    z_list = ones(size(solenoid_and_pump_on_list,2));
    velocity = 0;
    z_list(1) = z0;

    for i = 2:numel(solenoid_and_pump_on_list)
        velocity = velocity + findZdotdot(solenoid_and_pump_on_list(i), velocity, p);
        z_list(i) = z_list(i-1) + velocity;
    end
end

% first row represents if the solenoid is on (1) or off (0)
% second row represents if the pump is on (1) or off (0)
submerge_then_resurface = [1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0;...
                           0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1];
zlist = fixed_mass_path(50, p.volume_submarine*800, p);
test_visualization(zlist)
zlist
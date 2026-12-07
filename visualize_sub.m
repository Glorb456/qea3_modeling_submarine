
function [] = visualize_sub(zlist)
    mid = [0,zlist];
    rel_sub_x = [-.5, .5, .5, -.5, -.5];
    rel_sub_y = [-.25, -.25, .25, .25, -.25];
    rel_left_center = [0, -.5];
    rel_right_center = [0, .5];
    r = .25;
    
    theta_1 = linspace(pi/2, 3*pi/2, 100);
    theta_2 = linspace(-pi/2, pi/2, 100);
    x_front_rel = rel_left_center(2) + r * cos(theta_1);
    y_front_rel = rel_left_center(1) + r * sin(theta_1);
    
    x_back_rel = rel_right_center(2) + r * cos(theta_2);
    y_back_rel = rel_right_center(1) + r * sin(theta_2);
    
    sub_x = mid(1) - rel_sub_x;
    sub_y = mid(2) - rel_sub_y;
    
    x_front = mid(1) - x_front_rel;
    y_front = mid(2) - y_front_rel;
    
    x_back = mid(1) - x_back_rel;
    y_back = mid(2) - y_back_rel;
    
    hold on
    plot(sub_x, sub_y, 'Color', 'w');
    plot(x_front, y_front, 'Color', 'w')
    plot(x_back,y_back, 'Color', 'w')

    axis equal;
    
    hold off

end 
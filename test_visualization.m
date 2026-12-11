
function [] = test_visualization(pts)
    figure;
    pts = -1*pts;
    for k = 1:numel(pts)
        cla;                  % clear the previous frame
        hold on;
        set(gca, 'Color', [0 0 .2])
        visualize_sub(pts(k));   % your existing function, one point at a time
        xlim([-2,2])
        ylim([min(pts)-5,max(pts)+5])
        drawnow;
        pause(0.1);           % playback speed
    end
end 

% tests pts: [0 0.5 1 1.5 2 2.5 3 2.5 2.5 2 2 1.5 1.5 1 1 0 0 0 -1 -1 -1 -1];   % your 1D vector of points

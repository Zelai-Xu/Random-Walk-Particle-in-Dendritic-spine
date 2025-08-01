% Define the time steps
clear;
% v = VideoWriter('output.mp4', 'MPEG-4');  % Or use 'Uncompressed AVI' for AVI format
% v.FrameRate = 10;  % Set desired frame rate
% open(v);
load("myWorkspace.mat")
time_steps = 100:100:10000;
num_steps = length(time_steps);

% --- Determine axis limits from the final frame ---
final_data = load('loc_t5000.txt');
xrange = [min(final_data(:,1)), max(final_data(:,1))];
yrange = [min(final_data(:,2)), max(final_data(:,2))];
zrange = [min(final_data(:,3)), max(final_data(:,3))];

% Optional: add some margins
xrange = xrange + [-0.0, 0.0] * range(xrange);
yrange = yrange + [-0.0, 0.0] * range(yrange);
zrange = zrange + [-0, 0] * range(zrange);

% --- Set up the figure ---
figure;
xlabel('X'); ylabel('Y'); zlabel('Z');
axis equal;
grid on;
view(3);
title('Particle Evolution Animation');
hold on
for i_r=1:Num_ryr
    % Inputs
    center = loc_ryr(i_r,1:3);

    % Generate and plot sphere
    [X, Y, Z] = sphere(30);
    
    surf(R_RyR*X + center(1), R_RyR*Y + center(2), R_RyR*Z + center(3), ...
    'FaceAlpha', 0.3, 'EdgeColor', 'none', 'FaceColor', 'b');
    
end

plot3(X_SA,Y_SA,Z_SA,'.','Color',[0.8,0.8,0.8])
h1=scatter3(final_data(:,1), final_data(:,2), final_data(:,3), 10, 'filled','black');
for i_b=1:1:Num_buffer
    % Inputs
    center = loc_buffer_c(i_b,1:3);

    % Generate and plot sphere
    plot3( center(1), center(2),  center(3),'.', ...
     'Color', 'r');
    % Inputs
    center = loc_buffer_n(i_b,1:3);

    % Generate and plot sphere
    plot3( center(1),  center(2),  center(3),'.', ...
    'Color', 'y');

end
for i_r=1:Num_MCU
    % Inputs
    center = loc_MCU(i_r,1:3);

    % Generate and plot sphere
    [X, Y, Z] = sphere(30);
    surf(R_MCU*X + center(1), R_MCU*Y + center(2), R_MCU*Z + center(3), ...
    'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', 'g');

end
hold off
% --- Animation loop ---
for i = 1:1:num_steps
    t = time_steps(i);
    fname = sprintf('loc_t%d.txt', t);
    
    % Load particle coordinates
    coords = load(fname);
    [P_number,~] = size(coords);
   
    set(h1, 'XData', coords(:,1), ...
            'YData', coords(:,2), ...
            'ZData', coords(:,3));
    
    title(sprintf('Particle Positions at t = %d and Number Ca=%d', t,P_number));
    % Fix axis limits based on last frame
    xlim(xrange);
    ylim(yrange);
    zlim(zrange);
    drawnow;
    %pause(0.1);  % Adjust to speed up or slow down
    % % Capture and write the frame
    % frame = getframe(gcf);
    % writeVideo(v, frame);
end
% % Finish writing
% close(v);
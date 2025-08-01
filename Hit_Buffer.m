function [loc_ca,buffer]=Hit_Buffer(loc_ca,buffer,R_buffer,t_refractory,k_off,dt)

% Variable: buffer
% 1-3: location
% 4: State Binding 1: 1--occupied 0--empty;
% 5: State Binding 2: 1--occupied 0--empty;
% 6: Timer for Refractory Period of N-lobe Binding 1;
% 7: Timer for Refractory Period of N-lobe Binding 2;
% 8: Random dwell time limit of N-lobe Binding 1;
% 9: Random dwell time limit of N-lobe Binding 2;
% 10: Timer since arrested Binding 1;
% 11: Timer since arrested Binding 2;


% Variable: R_buffer
% The radium that Ca can be captured by buffer

% Variable: loc_ca
% 1-3 : x, y, z coordinate;
% 4 : Is Ca arrested? 
% 2-- arrested by Binding 2 
% 1-- arrested by Binding 1  
% 0--free;


%% To capture the particle 
if norm(loc_ca(1:3)-buffer(1:3))<R_buffer ... % Ca locates near buffer
        && buffer(4)==0 ... % There is empty Binding1
        && buffer(6) > t_refractory ...
        && loc_ca(4)==0 ... % Ca in a free state

        loc_ca(4)=1; % Ca is arrested by Binding 1;
        buffer(4)=1; % Binding 1 becomes occupied;
        buffer(8)=exprnd(k_off); % A dwell time is assigned by a random generater
        buffer(10)=0; % Refresh the timer

elseif norm(loc_ca(1:3)-buffer(1:3))<R_buffer ... % Ca locates near buffer
        && buffer(5)==0 ... % There is empty Binding1
        && buffer(7) > t_refractory ...
        && loc_ca(4)==0 ... % Ca in a free state

        loc_ca(4)=2; % Ca is arrested by Binding 2;
        buffer(5)=1; % Binding 2 becomes occupied;
        buffer(9)=exprnd(k_off); 
        buffer(11)=0; 
end

%% To release the Ca 
if norm(loc_ca(1:3)-buffer(1:3))<R_buffer ... % Ca locates near buffer
        && loc_ca(4)==1 ... % Ca in arrested state at Binding 1
        && buffer(10)>buffer(8) % Timer reaches the dwell time 
    buffer(4)=0; % The binding 1 become empty 
    buffer(6)=0; % Timer of Refractory Period is refreshed
    % Update Ca in a random place around buffer.
    % Set its state to free 0
    [loc_ca]=random_update(buffer,2*R_buffer);
    
end

if norm(loc_ca(1:3)-buffer(1:3))<R_buffer ... % Ca locates near buffer
        && loc_ca(4)==2 ... % Ca in arrested state at Binding 1
        && buffer(11)>buffer(9) % Timer reaches the dwell time 
    buffer(5)=0; % The binding 1 become empty 
    buffer(7)=0; % Timer of Refractory Period is refreshed
    % Update Ca in a random place around buffer.
    % Set its state to free 0
    [loc_ca]=random_update(buffer,2*R_buffer);
end


end

function [loc_ca]=random_update(buffer,R)
    % Generate a random location at sphere with radius 2R_buffer to release
    theta = 2 * pi * rand();          % Azimuthal angle [0, 2pi]
    phi = acos(2 * rand() - 1);       % Polar angle [0, pi]
    center=buffer(1:3);

    % Convert spherical to Cartesian coordinates
    x = center(1)+R*sin(phi) .* cos(theta);
    y = center(2)+R*sin(phi) .* sin(theta);
    z = center(3)+R*cos(phi);
    loc_ca=[x,y,z,0]; % Ca is place in a new place and become free state; 
end
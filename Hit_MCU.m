function [loc_ca,MCU]  = Hit_MCU(loc_ca,MCU,R_MCU,t_refractory,t_dwell)
% Variable: loc_ca
% 1-3 : x, y, z coordinate;
% 4 : Is Ca arrested? 
% 2-- arrested by Binding 2 
% 1-- arrested by Binding 1  
% 0--free;

% Variable: MCU
% 1-3: location
% 4: State Binding 1: 1--occupied 0--empty;
% 5: State Binding 2: 1--occupied 0--empty;
% 6: State Binding 3: 1--occupied 0--empty;
% 7: Timer for Refractory Period Binding 1;
% 8: Timer for Refractory Period Binding 2;
% 9: Timer for Refractory Period Binding 3;
% 10: Timer since arrested Binding 1;
% 11: Timer since arrested Binding 2;
% 12: Timer since arrested Binding 2;
% 13: State of MCU: 1--Open 0--Close

%% To capture the particle 
if norm(loc_ca(1:3)-MCU(1:3))<R_MCU ... % Ca locates near MCU
        && MCU(4)==0 ... % There is empty Binding1
        && MCU(7) > t_refractory ...
        && loc_ca(4)==0 ... % Ca in a free state

        loc_ca(4)=1; % Ca is arrested by Binding 1;
        MCU(4)=1; % Binding 1 becomes occupied;
        MCU(10)=0; % Refresh the arrest timer

elseif norm(loc_ca(1:3)-MCU(1:3))<R_MCU ... % Ca locates near RyR
        && MCU(5)==0 ... % There is empty Binding2
        && MCU(8) > t_refractory ...
        && loc_ca(4)==0 ... % Ca in a free state

        loc_ca(4)=2; % Ca is arrested by Binding 2;
        MCU(5)=1; % Binding 2 becomes occupied;
        MCU(11)=0; 

elseif  norm(loc_ca(1:3)-MCU(1:3))<R_MCU ... % Ca locates near RyR
        && MCU(6)==0 ... % There is empty Binding3
        && MCU(9) > t_refractory ...
        && loc_ca(4)==0 ... % Ca in a free state

        loc_ca(4)=3; % Ca is arrested by Binding 3;
        MCU(6)=1; % Binding 2 becomes occupied;
        MCU(12)=0;
end

%% To release the Ca 
if      norm(loc_ca(1:3)-MCU(1:3))<R_MCU ... % Binding 1 is occupied
        && loc_ca(4)==1 ... % Ca in arrested state at Binding 1
        && MCU(10)>t_dwell ...% Timer reaches the dwell time
        && (MCU(5)==0 ||MCU(6)==0) % Binding 2 or 3 is empty 

    [loc_ca]=random_update(MCU,R_MCU); % Ca become free state 
    MCU(4)=0; % The binding 1 become empty 
    MCU(7)=0; % Timer of Refractory Period is refreshed

end

if      norm(loc_ca(1:3)-MCU(1:3))<R_MCU ... % Binding 2 is occupied
        && loc_ca(4)==2 ... % Ca in arrested state at Binding 1
        && MCU(11)>t_dwell ...% Timer reaches the dwell time 
        && (MCU(4)==0||MCU(6)==0) % Binding 1 or 3 is empty 

    [loc_ca]=random_update(MCU,R_MCU); % Ca become free state 
    MCU(5)=0; % The binding 2 become empty 
    MCU(8)=0; % Timer of Refractory Period is refreshed

end

if      norm(loc_ca(1:3)-MCU(1:3))<R_MCU ... % Binding 2 is occupied
        && loc_ca(4)==3 ... % Ca in arrested state at Binding 1
        && MCU(12)>t_dwell ...% Timer reaches the dwell time 
        && (MCU(4)==0||MCU(5)==0) % Binding 1 or 2 is empty 

    [loc_ca]=random_update(MCU,R_MCU); % Ca become free state 
    MCU(6)=0; % The binding 3 become empty 
    MCU(9)=0; % Timer of Refractory Period is refreshed

end

end

function [loc_ca]=random_update(MCU,R)
    % Generate a random location at sphere with radius 2R_buffer to release
    theta = 2 * pi * rand();          % Azimuthal angle [0, 2pi]
    phi = acos(2 * rand() - 1);       % Polar angle [0, pi]
    center=MCU(1:3);

    % Convert spherical to Cartesian coordinates
    x = center(1)+R*sin(phi) .* cos(theta);
    y = center(2)+R*sin(phi) .* sin(theta);
    z = center(3)+R*cos(phi);
    loc_ca=[x,y,z,0]; % Ca is place in a new place and become free state; 
end
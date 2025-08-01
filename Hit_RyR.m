function [loc_ca,RyR] = Hit_RyR(loc_ca,RyR,R_RyR,t_refractory,t_dwell,t_release)
% Variable: loc_ca
% 1-3 : x, y, z coordinate;
% 4 : Is Ca arrested? 
% 2-- arrested by Binding 2 
% 1-- arrested by Binding 1  
% 0--free;

% Variable: RyR
% 1-3: location
% 4: State Binding 1: 1--occupied 0--empty;
% 5: State Binding 2: 1--occupied 0--empty;
% 6: Timer for Refractory Period of N-lobe Binding 1;
% 7: Timer for Refractory Period of N-lobe Binding 2;
% 8: Timer since arrested Binding 1;
% 9: Timer since arrested Binding 2;
% 10: Timer since Ca start to release; 

% Variable: t_refractory
% The refractory period for the binding point
%% To capture the particle 
if norm(loc_ca(1:3)-RyR(1:3))<R_RyR ... % Ca locates near RyR
        && RyR(4)==0 ... % There is empty Binding1
        && RyR(6) > t_refractory ...
        && loc_ca(4)==0 ... % Ca in a free state

        loc_ca(4)=1; % Ca is arrested by Binding 1;
        RyR(4)=1; % Binding 1 becomes occupied;
        RyR(8)=0; % Refresh the arrest timer

elseif norm(loc_ca(1:3)-RyR(1:3))<R_RyR ... % Ca locates near RyR
        && RyR(5)==0 ... % There is empty Binding1
        && RyR(7) > t_refractory ...
        && loc_ca(4)==0 ... % Ca in a free state

        loc_ca(4)=2; % Ca is arrested by Binding 2;
        RyR(5)=1; % Binding 2 becomes occupied;
        RyR(9)=0; 
end

%% To release the Ca 
if      norm(loc_ca(1:3)-RyR(1:3))<R_RyR ... % Binding 1 is occupied
        && loc_ca(4)==1 ... % Ca in arrested state at Binding 1
        && RyR(8)>t_dwell ...% Timer reaches the dwell time
        && RyR(5)==0 % Binding 2 is empty 

    [loc_ca]=random_update(RyR,2*R_RyR); % Ca become free state 
    RyR(4)=0; % The binding 1 become empty 
    RyR(6)=0; % Timer of Refractory Period is refreshed

end

if      norm(loc_ca(1:3)-RyR(1:3))<R_RyR ... % Binding 2 is occupied
        && loc_ca(4)==2 ... % Ca in arrested state at Binding 2
        && RyR(9)>t_dwell ...% Timer reaches the dwell time 
        && RyR(4)==0 % Binding 1 is empty 

    [loc_ca]=random_update(RyR,2*R_RyR); % Ca become free state 
    RyR(5)=0; % The binding 2 become empty 
    RyR(7)=0; % Timer of Refractory Period is refreshed

end

%% When RyR is activated, two Ca is released after t_release

if  norm(loc_ca(1:3)-RyR(1:3))<R_RyR ... % Binding 1 is occupied
        && loc_ca(4)==1 ... % Ca in arrested state at Binding 1
        && RyR(10)>t_release ...% Timer reaches the dwell time
        && RyR(5)==1 % Binding 2 is empty 

    loc_ca(4)=0; % Ca become free state 
    RyR(7)=0; % Timer of Refractory Period is refreshed
end

if  norm(loc_ca(1:3)-RyR(1:3))<R_RyR ... % Binding 2 is occupied
        && loc_ca(4)==2 ... % Ca in arrested state at Binding 1
        && RyR(10)>t_release ...% Timer reaches the dwell time 
        && RyR(4)==1 % Binding 1 is empty 

    loc_ca(4)=0; % Ca become free state 
    RyR(6)=0; % Timer of Refractory Period is refreshed
end


end

function [loc_ca]=random_update(RyR,R)
    % Generate a random location at sphere with radius 2R_buffer to release
    theta = 2 * pi * rand();          % Azimuthal angle [0, 2pi]
    phi = acos(2 * rand() - 1);       % Polar angle [0, pi]
    center=RyR(1:3);

    % Convert spherical to Cartesian coordinates
    x = center(1)+R*sin(phi) .* cos(theta);
    y = center(2)+R*sin(phi) .* sin(theta);
    z = center(3)+R*cos(phi);
    loc_ca=[x,y,z,0]; % Ca is place in a new place and become free state; 
end
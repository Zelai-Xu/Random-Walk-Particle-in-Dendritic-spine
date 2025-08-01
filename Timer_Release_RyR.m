function [RyR,new_ca]=Timer_Release_RyR(RyR,R_RyR,t_refractory,t_release,dt)
%% Release 10 Particle when activited 
new_ca=[];
if RyR(4)==1 && RyR(5)==1 && RyR(10)>t_release % Both Bindings are occupied 
    % Place 5 Ca surrounding 
    % It is 10 Ca in total. But two binding Ca will be release one by one
    % 5 Ca release with each binding Ca.
    % Number of points
    N = 10;
    center=RyR(1:3);
    R=2*R_RyR;

    % Generate random points on the unit sphere
    theta = 2 * pi * rand(N, 1);          % Azimuthal angle [0, 2pi]
    phi = acos(2 * rand(N, 1) - 1);       % Polar angle [0, pi]

    % Convert spherical to Cartesian coordinates
    x = center(1)+R*sin(phi) .* cos(theta);
    y = center(2)+R*sin(phi) .* sin(theta);
    z = center(3)+R*cos(phi);

    % Combine into a matrix of coordinates
    new_ca = [x, y, z, zeros(N,1)];
    RyR(10)=0;
    RyR(4)=0; % The binding 1 become empty 
    RyR(5)=0; % The binding 2 become empty 
end
%% To account the time lapse
if RyR(4)==1  % if Binding 1 is occupied
    RyR(8)=RyR(8)+dt; % Timer has been started
end

if RyR(5)==1
    RyR(9)=RyR(9)+dt;
end

if RyR(6) <= t_refractory % if the RyR is in Refractory Period
    RyR(6) = RyR(6) +dt;
end

if RyR(7) <= t_refractory
    RyR(7) = RyR(7) +dt;
end

if RyR(4)==1 && RyR(5)==1 % Both Bindings are occupied
    RyR(10) = RyR(10) +dt;
end


end
%%-----------
% v1: One particle walks randomly in a sphere;
% v2: Multiple particles walk randomly; 
%     Implement the strict formula;
%     Add particle RyR, MCU, Buffer
% Author: Zelai Xu (2025)
clear;
%% Numerical setup
dt=1e-6;
time_to_run=1e-2;%100e-3; 
t=0;
% Parameters 
D=350; % unit:micrometer
Output_time_trace=100*dt;
Output_time_state=100*dt;

%% Creat the boundary  
R_wall=0.4; %unit: micrometer
H_neck=0.5;
R_neck=0.15;
H_den=5;
R_den=0.585;

z_neck_top=-sqrt(R_wall^2-R_neck^2); % The connect location between sphere and cylinder

z_center_den=z_neck_top-H_neck-sqrt(R_den^2-R_neck^2);

max_point_h=20;
max_point_r=2*max_point_h;
dx=2*pi*R_wall/max_point_r; % The estimated distance between wall points

z_theta=0:pi/max_point_h:pi;
z_coor=R_wall*cos(z_theta);
R_z=@(z) sqrt(R_wall^2-z^2);
X_BC=[];
Y_BC=[];
Z_BC=[];

%Generate the wall points for sphere
for z=z_coor
    if (z>z_neck_top)
    Rz= R_z(z);
    num_at_z=floor(Rz/R_wall*max_point_r)+1;
    dtheta=2*pi/num_at_z;
    theta = 0:dtheta:2*pi-dtheta;
    for i=1:num_at_z
    Z_BC(end+1)=z;
    X_BC(end+1)=Rz*sin(theta(i));
    Y_BC(end+1)=Rz*cos(theta(i));
    end
    end
end

% Generate the wall points for neck
z_neck=z_neck_top:-dx:z_neck_top-H_neck;
dtheta_neck=dx/R_neck;
r_neck_num=ceil(2*pi/dtheta_neck);
for z=z_neck
    for i=1:r_neck_num
        Z_BC(end+1)=z;
        X_BC(end+1)=R_neck*sin(dtheta_neck*i);
        Y_BC(end+1)=R_neck*cos(dtheta_neck*i);
    end
end

% Generate the wall points for den
center_den_x=-H_den/2:dx:H_den/2;
dtheta_den=dx/R_den;
r_den_num=ceil(2*pi/dtheta_den);

for x=center_den_x
    for i=1:r_den_num
        x_temp=x;
        y_temp=R_den*sin(dtheta_den*i);
        z_temp=R_den*cos(dtheta_den*i)+z_center_den;
        if z_temp>z_center_den && sqrt(x_temp^2+y_temp^2)<R_neck
        else
            X_BC(end+1)=x_temp;
            Z_BC(end+1)=z_temp;
            Y_BC(end+1)=y_temp;
        end
    end
end

% Creat points for SA
dx_sa=dx/2;
R_SA=R_wall/2;
R_neck_SA=R_neck/2;
H_neck_SA=-z_neck_top+H_neck-sqrt(R_SA^2-R_neck_SA^2);
neck_top_SA=-sqrt(R_SA^2-R_neck_SA^2);
% Creat sphere for spine apparatus (SA)
n_points=ceil(pi*R_SA/dx_sa);
z_theta=0:pi/n_points:pi;
z_coor=R_SA*cos(z_theta);
R_z=@(z) sqrt(R_SA^2-z^2);
X_SA=[];
Y_SA=[];
Z_SA=[];
for z=z_coor
    if (z>neck_top_SA)
        Rz= R_z(z);
        num_at_z=ceil(2*pi*Rz/dx_sa);
        dtheta=2*pi/num_at_z;
        theta = 0:dtheta:2*pi-dtheta;
        for i=1:num_at_z
            Z_SA(end+1)=z;
            X_SA(end+1)=Rz*sin(theta(i));
            Y_SA(end+1)=Rz*cos(theta(i));
        end
    end
end

% Creat cylinder for spine apparatus (SA)
z_neck=neck_top_SA:-dx:neck_top_SA-H_neck_SA;
dtheta_neck=dx_sa/R_neck_SA;
r_neck_num=ceil(2*pi/dtheta_neck);
for z=z_neck
    for i=1:r_neck_num
        Z_SA(end+1)=z;
        X_SA(end+1)=R_neck_SA*sin(dtheta_neck*i);
        Y_SA(end+1)=R_neck_SA*cos(dtheta_neck*i);
    end
end

% Cover cylinder neck 
for r=dx_sa:dx_sa:R_neck_SA
    dtheta=dx_sa/r;
    for theta=0:dtheta:2*pi
        Z_SA(end+1)=neck_top_SA-H_neck_SA;
        X_SA(end+1)=r*sin(theta);
        Y_SA(end+1)=r*cos(theta);
    end 
end 

%-----Creat the ball for mito-----
R_mito=0.4;
gap_m_r=0.05; % The gap between RyR and mito
center_mito=[0,0,-neck_top_SA-H_neck_SA-R_mito-gap_m_r-R_mito];
n_points=ceil(pi*R_mito/dx);
z_theta=0:pi/n_points:pi;
z_coor=R_mito*cos(z_theta);
R_z=@(z) sqrt(R_mito^2-z^2);
X_mito=[];
Y_mito=[];
Z_mito=[];
for z=z_coor
    Rz= R_z(z);
    num_at_z=ceil(2*pi*Rz/dx);
    dtheta=2*pi/num_at_z;
    theta = 0:dtheta:2*pi-dtheta;
    for i=1:num_at_z
        Z_mito(end+1)=center_mito(3)+z;
        X_mito(end+1)=center_mito(1)+Rz*sin(theta(i));
        Y_mito(end+1)=center_mito(2)+Rz*cos(theta(i));
    end

end

X_BC=[X_BC,X_SA,X_mito];
Y_BC=[Y_BC,Y_SA,Y_mito];
Z_BC=[Z_BC,Z_SA,Z_mito];
num_bp=length(Z_BC);
BC_particle=[X_BC',Y_BC',Z_BC'];

% hold on
%  plot3(X_BC,Y_BC,Z_BC,'.')
%  plot3(X_SA,Y_SA,Z_SA,'.')
%  plot3(X_mito,Y_mito,Z_mito,'.')
% hold off
%% Creat Buffer particle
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
Num_buffer_den=6000;
Num_buffer_spine=0;

t_refractory=10e-3; % s 10ms for test it was set as 1 ms
k_off_c= 1; % s 1s
k_off_n= 10e-3; % s 10ms
R_buffer = 10e-3; % unit: mirco ~10nm
L_buffer = 2*R_buffer+4e-3; %The distance between lobe N and C


% to accelerate the calculation we only place buffer in den
H_den_buffer=1.6;

[buffer_n,buffer_c,Num_buffer]=random_buffer_NC(Num_buffer_den,Num_buffer_spine,...
                            L_buffer,R_wall,z_neck_top,H_neck,R_neck,...
                        R_den,z_center_den,R_SA,neck_top_SA,H_neck_SA,...
                        center_mito,R_mito,R_neck_SA,H_den,H_den_buffer);
loc_buffer_c=zeros(Num_buffer,11); % initialize loc_buffer
loc_buffer_n=zeros(Num_buffer,11); % initialize loc_buffer

loc_buffer_n(:,1:3)=buffer_n; % Random location
loc_buffer_c(:,1:3)=buffer_c; % Random location

loc_buffer_c(:,4:5)=0; % All binding is empty
loc_buffer_c(:,6:7)=t_refractory+dt; % All binding is ready to binding;
loc_buffer_c(:,8:9)=0; % Initial value doesn't matter 
loc_buffer_c(:,10:11)=0; 

loc_buffer_n(:,4:5)=0; % All binding is empty
loc_buffer_n(:,6:7)=t_refractory+dt; % All binding is ready to binding;
loc_buffer_n(:,8:9)=0; % Initial value doesn't matter 
loc_buffer_n(:,10:11)=0; 

% Build spatial search trees (if buffer locations are fixed, do this once)
Mdl_c = createns(loc_buffer_c(:,1:3), 'NSMethod', 'kdtree');
Mdl_n = createns(loc_buffer_n(:,1:3), 'NSMethod', 'kdtree');
%% Creat RyR particle
% Variable: RyR
% 1-3: location
% 4: State Binding 1: 1--occupied 0--empty;
% 5: State Binding 2: 1--occupied 0--empty;
% 6: Timer for Refractory Period of N-lobe Binding 1;
% 7: Timer for Refractory Period of N-lobe Binding 2;
% 8: Timer since arrested Binding 1;
% 9: Timer since arrested Binding 2;
% 10: Timer since Ca start to release; 

Num_layer=4;
Num_per_layer=9;
Num_ryr=Num_layer*Num_per_layer;

z_lay1=neck_top_SA-H_neck_SA;
dz_layer=R_neck_SA/2;%0.25/3;

loc_ryr=zeros(Num_ryr,10);
for i=1:Num_layer
    for j=1:Num_per_layer
        dtheta=2*pi/(Num_per_layer);
        x_ryr=R_neck_SA*sin(dtheta*(j-1));
        y_ryr=R_neck_SA*cos(dtheta*(j-1));
        z_ryr=z_lay1+dz_layer*(i-1);
        num=(i-1)*Num_per_layer+j;
        loc_ryr(num,1:3)=[x_ryr,y_ryr,z_ryr];
    end
end

% RyR Properties 
refractory_RyR=4.5e-3;
R_RyR=10e-3;
t_dwell_ryr=7.5e-3;
t_release=0.25e-3;

loc_ryr(:,4:5)=0;
loc_ryr(:,6:7)=refractory_RyR+0.1;
loc_ryr(:,8:9)=0;
loc_ryr(:,10)=0;

%% Creat MCU on the surface of mito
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

Num_MCU = 50;
refractory_MCU = 1e-3;
R_MCU = 10e-3;
t_dwell_mcu = 20e-3;

% Select points that satisfy the Z_mito condition
idx_valid = find(Z_mito > center_mito(3));  % <-- change this condition as needed

% Make sure there are enough points to choose from
if length(idx_valid) < Num_MCU
    error('Not enough points satisfy the Z_mito condition.');
end

% Randomly choose 50 from the valid indices
num_select = idx_valid(randperm(length(idx_valid), Num_MCU));

% Assign selected coordinates
loc_MCU = zeros(Num_MCU, 13);
loc_MCU(:,1:3) = [X_mito(num_select)', Y_mito(num_select)', Z_mito(num_select)'];

loc_MCU(:,4:6)=0;
loc_MCU(:,7:9)=refractory_MCU+dt;
loc_MCU(:,10:12)=0;
loc_MCU(:,13)=0;

save('myWorkspace.mat')

%% Creat the moving Ca particle
N_num=1000; % number of particle 
Initial_loc=[0,0, R_wall-0.01];

loc=zeros(N_num,4);
% 1-3 colume: x, y, z coordinate;
% 4 colume: Timer since arrested 
% 4 : Is Ca arrested? 
% 0--free;
% 1-- arrested by Binding 1 
% 2-- arrested by Binding 2 
% ....

for i=1:N_num
    loc(i,1:3)=Initial_loc;
end


% File to record data
fid_trace1 = fopen('loc_single_particle1.txt', 'w');
fid_trace2 = fopen('loc_single_particle2.txt', 'w');
while (t<time_to_run)

    for i_p=1:N_num
    %% Update the velocity and location

    % if loc(i_p,4)==0 % Ca is in free state  
    % vel= sqrt(2*D*dt)* randn(1, 3);
    % loc(i_p,1:3) = loc(i_p,1:3) + vel;
    % end
    %%  Calculate the reflection from the wall
    inside_ball= norm(loc(i_p,1:3))<R_wall;
    inside_neck= loc(i_p,3)<z_neck_top && loc(i_p,3)>z_neck_top-H_neck ...
        && norm([loc(i_p,1),loc(i_p,2)])<R_neck;
    %Notice: If |x| > H_den/2, the point goes out of domain and we simply
    %delete it. So we don't consider the reflection condition.
    inside_den= norm([loc(i_p,2),loc(i_p,3)-z_center_den])<R_den;
    inside_spine=inside_ball || inside_neck || inside_den;
    inside_ball_SA= norm(loc(i_p,1:3))<R_SA;
    inside_neck_SA=loc(i_p,3)<neck_top_SA && loc(i_p,3)>neck_top_SA-H_neck_SA ...
        && norm([loc(i_p,1),loc(i_p,2)])<R_neck_SA;
    inside_SA =inside_ball_SA||inside_neck_SA;
    inside_mit = norm(loc(i_p,1:3)-center_mito)<R_mito;

    if inside_spine&&(~inside_SA)&&(~inside_mit)
    else
        % Particle is out side 
        % Find the closest particle section
        % Initially, it start from a obvious far points to enter loop
        closest_loc1=[100*R_wall,100*R_wall,100*R_wall]; % closest
        closest_loc2=[100*R_wall,100*R_wall,100*R_wall]; % second closest
        closest_loc3=[100*R_wall,100*R_wall,100*R_wall]; % third closest
        closest_loc4=[100*R_wall,100*R_wall,100*R_wall]; % fourth closest
        dist_close1=norm(loc(i_p,1:3)-closest_loc1);
        dist_close2=norm(loc(i_p,1:3)-closest_loc2);
        dist_close3=norm(loc(i_p,1:3)-closest_loc3);
        dist_close4=norm(loc(i_p,1:3)-closest_loc4);
        for i=1:num_bp
            dist=norm(loc(i_p,1:3)-BC_particle(i,:));
            if dist<dist_close1
                closest_loc4= closest_loc3;
                closest_loc3= closest_loc2;
                closest_loc2= closest_loc1;
                closest_loc1= BC_particle(i,:);
                dist_close3=dist_close2;
                dist_close2=dist_close1;
                dist_close1=dist;
            elseif dist<dist_close2
                closest_loc4= closest_loc3;
                closest_loc3= closest_loc2;
                closest_loc2= BC_particle(i,:);
                dist_close3=dist_close2;
                dist_close2=dist;
            elseif dist<dist_close3
                closest_loc4= closest_loc3;
                closest_loc3=BC_particle(i,:);
                dist_close3=dist;
            elseif dist<dist_close4
                closest_loc4=BC_particle(i,:);
                dist_close4=dist;
            end   
        end
        if closest_loc1==closest_loc2
            disp('Error:closest_loc1==closest_loc2')
            return;
        end
        if closest_loc2==closest_loc3
            disp('Error:closest_loc2==closest_loc3')
            return;
        end
        P1=closest_loc1;
        P2=closest_loc2;
        P3=closest_loc3;
        P4=closest_loc4;
        P = loc(i_p,1:3);

        % Plane normal
        v1 = P3 - P2;
        v2 = P2 - P1;
        n = cross(v1, v2);
        if n ==0
            v1 = P4 - P2;
            v2 = P2 - P1;
            n = cross(v1, v2);
        end
        n_unit = n / norm(n);
        if isnan(n_unit)
        disp('Error: NAN is detacted.')
        return;
        end

        % Vector from plane to point
        w = P - P1;

        % Signed distance to plane
        d = dot(w, n_unit);

        % Reflection point
        P_reflected = P - 2 * d * n_unit;

        loc(i_p,1:3)=P_reflected;
        
    end

    %% When Ca hits the buffer
    if loc(i_p,3) < z_neck_top-H_neck + 2*R_buffer % Buffer only appear below z_neck_top-H_neck
        idx_c = rangesearch(Mdl_c, loc(i_p,1:3), R_buffer);
        for i_buffer = idx_c{1}
        [loc(i_p,:), loc_buffer_c(i_buffer,:)] = Hit_Buffer(loc(i_p,:), loc_buffer_c(i_buffer,:), R_buffer, t_refractory, k_off_c, dt);
        end
        idx_n = rangesearch(Mdl_n, loc(i_p,1:3), R_buffer);
        for i_buffer = idx_n{1}
        [loc(i_p,:), loc_buffer_n(i_buffer,:)] = Hit_Buffer(loc(i_p,:), loc_buffer_n(i_buffer,:), R_buffer, t_refractory, k_off_n, dt);
        end
    end

    %% When Ca hits the RyR 

        for i_ryr=1:Num_ryr
            if norm(loc(i_p,1:3)-loc_ryr(i_ryr,1:3))<R_RyR
            [loc(i_p,:),loc_ryr(i_ryr,:)] = Hit_RyR(loc(i_p,:),loc_ryr(i_ryr,:),R_RyR,refractory_RyR,t_dwell_ryr,t_release);
            end
        end 

    %% When Ca hits MCU

        for i_mcu=1:Num_MCU
            if norm(loc(i_p,1:3)-loc_MCU(i_mcu,1:3))<R_MCU
            [loc(i_p,:),loc_MCU(i_mcu,:)]  = Hit_MCU(loc(i_p,:),loc_MCU(i_mcu,:),R_MCU,refractory_MCU,t_dwell_mcu);
            end
        end

    end
    %Update the velocity and location
    % Logical index of free Ca particles
    is_free = loc(:,4) == 0;

    % Number of free particles
    N_free = sum(is_free);

    % Generate random displacements for all free particles at once
    % (uniform distribution in [-1, 1])
    vel = sqrt(2 * D * dt) * randn(N_free, 3);

    % Update positions for free particles
    loc(is_free, 1:3) = loc(is_free, 1:3) + vel;
    %% Update time
    t=t+dt;
    for i_buffer=1:Num_buffer
        [loc_buffer_c(i_buffer,:)]=Timer_Buffer(loc_buffer_c(i_buffer,:),t_refractory,dt);
        [loc_buffer_n(i_buffer,:)]=Timer_Buffer(loc_buffer_n(i_buffer,:),t_refractory,dt);
    end
    Ca_added=[];
    for i_ryr=1:Num_ryr
        [loc_ryr(i_ryr,:),new_ca]=Timer_Release_RyR(loc_ryr(i_ryr,:),R_RyR,refractory_RyR,t_release,dt);
        Ca_added=[Ca_added;new_ca];
    end
    for i_mcu=1:Num_MCU
        [loc_MCU(i_mcu,:)]=Timer_Open_MCU(loc_MCU(i_mcu,:),refractory_MCU,dt);
    end
    
    %% Update the Ca after the generation from ryr and check if all particle is in the domain
    loc=[loc;Ca_added];
    %% Delete Ca that go beyond the domain
    % Logical index of particles to delete
    index_delete = loc(:,1) < -H_den/2 | loc(:,1) > H_den/2;

    % Remove them all at once
    loc(index_delete, :) = [];

    [N_num,~]=size(loc);
    %% Output current state section 
    if abs(mod(t, Output_time_state)) < dt/2 ...
            || abs(mod(t, Output_time_state) - Output_time_state) <dt/2
         filename=strcat('loc_t',string(int32(t/dt)),'.txt');
    fid = fopen(filename, 'w'); 
    for i_p=1:N_num
    fprintf(fid, '%.6f %.6f %.6f %d\n', loc(i_p,:));  
    end
    % Close the file
    fclose(fid);
    % MCU STATE OUTPUT
    end
    %% Output representative 
    if (abs(mod(t, Output_time_trace)) < dt/2 || abs(mod(t, Output_time_trace) - Output_time_trace) <dt/2) ...
            && N_num>0
    fprintf(fid_trace1, '%.6f %.6f %.6f %d %d\n', loc(1,:),sum(loc_MCU(:,13)));
    sum_bond_mcu=sum(loc_MCU(:,4))+sum(loc_MCU(:,5))+sum(loc_MCU(:,6));
    fprintf(fid_trace2, '%.6f %d %d %d\n',t,N_num,sum_bond_mcu,sum(loc_MCU(:,13)));
    end
end

fclose(fid_trace1);
fclose(fid_trace2);

%% Output geometry info and RyR MCU Buffer location 

% %% plot single trace
% data1 = readmatrix('loc_single_particle1.txt');
% data2 = readmatrix('loc_single_particle2.txt');
% figure1 = figure('NumberTitle','off','Name','Figure','Color',[1 1 1]);
% axes1 = axes('Parent',figure1);
% hold(axes1,"on")
% xlabel('x')
% ylabel('y')
% zlabel('z')
% plot3(X_BC,Y_BC,Z_BC,'.','Color',[0.8,0.8,0.8])
% plot3(axes1,data1(:,1),data1(:,2),data1(:,3))
% plot3(axes1,data2(:,1),data2(:,2),data2(:,3))
% 
% for i_b=1:10:Num_buffer
%     % Inputs
%     center = loc_buffer_c(i_b,1:3);
% 
%     % Generate and plot sphere
%     [X, Y, Z] = sphere(30);
%     surf(axes1,R_buffer*X + center(1), R_buffer*Y + center(2), R_buffer*Z + center(3), ...
%     'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', 'r');
%     % Inputs
%     center = loc_buffer_n(i_b,1:3);
% 
%     % Generate and plot sphere
%     [X, Y, Z] = sphere(30);
%     surf(axes1,R_buffer*X + center(1), R_buffer*Y + center(2), R_buffer*Z + center(3), ...
%     'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', 'y');
% 
% end
% 
% for i_r=1:Num_ryr
%     % Inputs
%     center = loc_ryr(i_r,1:3);
% 
%     % Generate and plot sphere
%     [X, Y, Z] = sphere(30);
%     surf(axes1,R_RyR*X + center(1), R_RyR*Y + center(2), R_RyR*Z + center(3), ...
%     'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', 'b');
% 
% end
% 
% for i_r=1:Num_MCU
%     % Inputs
%     center = loc_MCU(i_r,1:3);
% 
%     % Generate and plot sphere
%     [X, Y, Z] = sphere(30);
%     surf(axes1,R_MCU*X + center(1), R_MCU*Y + center(2), R_MCU*Z + center(3), ...
%     'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', 'g');
% 
% end
% camlight;
% lighting gouraud;
% hold off

function [buffer_N,buffer_C,Num_buffer]=random_buffer_NC(Num_buffer_den,Num_buffer_spine,L,R_wall,z_neck_top,H_neck,R_neck,...
                        R_den,z_center_den,R_SA,neck_top_SA,H_neck_SA,...
                        center_mito,R_mito,R_neck_SA,H_den,H_den_buffer)
    % Generate a random location for buffer
    range_z=[z_center_den-R_den,R_wall];
    range_x=[-H_den_buffer/2,H_den_buffer/2];
    range_y=[-max(R_wall,R_den),max(R_wall,R_den)];
    Num_buffer_den=ceil(Num_buffer_den*((H_den_buffer*R_den^2*pi)-(pi*R_mito^2))/((H_den*R_den^2*pi)-(pi*R_mito^2)));
    Num_buffer=Num_buffer_den+Num_buffer_spine;
    i_den=0; %the number within the domain
    i_spine=0; %the number within the domain
    buffer_C_den=zeros(Num_buffer_den,3);
    buffer_C_spine=zeros(Num_buffer_spine,3);
    while i_den<Num_buffer_den || i_spine<Num_buffer_spine
        z=range_z(1)+(range_z(2)-range_z(1))*rand();
        x=range_x(1)+(range_x(2)-range_x(1))*rand();
        y=range_y(1)+(range_y(2)-range_y(1))*rand();
        p=[x,y,z];
        [inside_domain,inside_den] = P_in_domain(p,R_wall,z_neck_top,H_neck,R_neck,...
                        R_den,z_center_den,R_SA,neck_top_SA,H_neck_SA,...
                        center_mito,R_mito,R_neck_SA);
        if inside_domain
            if inside_den && i_den<Num_buffer_den
                i_den=i_den+1;
                buffer_C_den(i_den,:)=p;
            elseif ~inside_den && i_spine<Num_buffer_spine
                i_spine=i_spine+1;
                buffer_C_spine(i_spine,:)=p;
            end
        end
    end
    buffer_C=[buffer_C_spine;buffer_C_den];
    
    % Generate a random location at sphere with radius R
    theta = 2 * pi * rand(Num_buffer,1);          % Azimuthal angle [0, 2pi]
    phi = acos(2 * rand(Num_buffer,1) - 1);       % Polar angle [0, pi]
    center=buffer_C;

    % Convert spherical to Cartesian coordinates
    x = center(:,1)+L*sin(phi) .* cos(theta);
    y = center(:,2)+L*sin(phi) .* sin(theta);
    z = center(:,3)+L*cos(phi);
    buffer_N=[x,y,z]; 
end

function [inside_domain,inside_den] = P_in_domain(p,R_wall,z_neck_top,H_neck,R_neck,...
                        R_den,z_center_den,R_SA,neck_top_SA,H_neck_SA,...
                        center_mito,R_mito,R_neck_SA)
    %p: point with three number for x y z coordinate
    inside_ball= norm(p)<R_wall;
    inside_neck= p(3)<z_neck_top && p(3)>z_neck_top-H_neck ...
        && norm([p(1),p(2)])<R_neck;
    %Notice: If |x| > H_den/2, the point goes out of domain and we simply
    %delete it. So we don't consider the reflection condition.
    inside_den= norm([p(2),p(3)-z_center_den])<R_den;
    inside_spine=inside_ball || inside_neck || inside_den;
    inside_ball_SA= norm(p)<R_SA;
    inside_neck_SA=p(3)<neck_top_SA && p(3)>neck_top_SA-H_neck_SA ...
        && norm([p(1),p(2)])<R_neck_SA;
    inside_SA =inside_ball_SA||inside_neck_SA;
    inside_mit = norm(p-center_mito)<R_mito;

    inside_domain=inside_spine&&(~inside_SA)&&(~inside_mit);
end
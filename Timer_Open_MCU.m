function [MCU]=Timer_Open_MCU(MCU,t_refractory,dt)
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
%% ----Open of MCU--------
if MCU(4)==1 && MCU(5)==1 && MCU(6)==1
    MCU(13)=1;
end 

%% ----Account the time lapse----------
if MCU(4)==1 % if Binding 1 is occupied
    MCU(10)=MCU(10)+dt; % Timer has been started
end

if MCU(5)==1% if Binding 2 is occupied
    MCU(11)=MCU(11)+dt; 
end

if MCU(6)==1% if Binding 2 is occupied
    MCU(12)=MCU(12)+dt; 
end

if MCU(7) <= t_refractory % if the buffer is in Refractory Period
    MCU(7) = MCU(7) +dt;
end

if MCU(8) <= t_refractory 
    MCU(8) = MCU(8) +dt;
end

if MCU(9) <= t_refractory 
    MCU(9) = MCU(9) +dt;
end

end 
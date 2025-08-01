function [buffer] = Timer_Buffer(buffer,t_refractory,dt)

%% To account the time lapse 

if buffer(4)==1 % if Binding 1 is occupied
    buffer(10)=buffer(10)+dt; % Timer has been started
end

if buffer(5)==1
    buffer(11)=buffer(11)+dt; 
end

if buffer(6) <= t_refractory % if the buffer is in Refractory Period
    buffer(6) = buffer(6) +dt;
end

if buffer(7) <= t_refractory 
    buffer(7) = buffer(7) +dt;
end

end


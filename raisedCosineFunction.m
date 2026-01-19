function [p, t] = raisedCosineFunction(L, Nsym, alpha)
    % Function for generating raised cosine pulse
    % L - oversampling factor
    % Nsym - filter span in symbol durations  
    % alpha - roll-off factor (0 to 1)
    
    Tsym = 1;
    t = -(Nsym/2):1/L:(Nsym/2);  % time base
    
    % Initialize pulse
    p = zeros(size(t));
    
    for i = 1:length(t)
        t_val = t(i);
        if t_val == 0
            % At t=0, use limit value
            p(i) = 1;
        elseif abs(abs(2*alpha*t_val) - 1) < 1e-8
            % Special case at t = ±T/(2?)
            p(i) = (pi/4) * sinc(1/(2*alpha));
        else
            % General case
            numerator = sinc(t_val) * cos(pi*alpha*t_val);
            denominator = 1 - (2*alpha*t_val)^2;
            p(i) = numerator / denominator;
        end
    end
    
    % Normalize energy if needed
    p = p / max(p);
    
    % FIR filter delay
    filter_delay = (length(p)-1)/2;
end


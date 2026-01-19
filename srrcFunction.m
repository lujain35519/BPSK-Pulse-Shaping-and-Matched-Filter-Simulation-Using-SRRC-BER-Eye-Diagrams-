function [p, t] = srrcFunction(L, Nsym, alpha)
    Tsym = 1;
    t = -(Nsym/2):1/L:(Nsym/2);  % time base
    
    % Initialize pulse
    p = zeros(size(t));
    
    for i = 1:length(t)
        t_val = t(i);
        denom = pi * t_val * (1 - (4 * alpha * t_val)^2);
        
        if t_val == 0
            % At t=0
            p(i) = (1 + alpha * (4/pi - 1));
        elseif abs(4 * alpha * t_val) == 1
            % Special cases at t = ±T/(4?)
            p(i) = (alpha/sqrt(2)) * ((1 + 2/pi) * sin(pi/(4*alpha)) + ...
                                     (1 - 2/pi) * cos(pi/(4*alpha)));
        else
            % General SRRC formula
            term1 = sin(pi * (1 - alpha) * t_val);
            term2 = 4 * alpha * t_val * cos(pi * (1 + alpha) * t_val);
            numerator = term1 + term2;
            p(i) = numerator / denom;
        end
    end
    
    % Normalize energy
    p = p / sqrt(sum(p.^2));
end
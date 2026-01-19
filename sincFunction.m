function [p, t] = sincFunction(L, Nsym)
    % Function for generating sinc pulse for the given inputs
    % L - oversampling factor (number of samples per symbol)
    % Nsym - filter span in symbol durations
    % Returns the output pulse p(t) that spans the discrete-time base
    % -Nsym:1/L:Nsym. Also returns the filter delay.
    
    Tsym = 1;
    t = -(Nsym/2):1/L:(Nsym/2);  % unit symbol duration time-base
    
    % Generate sinc pulse: sinc(t) = sin(?t)/(?t)
    % For pulse shaping: sinc(t/Tsym) = sin(?t/Tsym)/(?t/Tsym)
    p = sinc(t/Tsym);
    
    % Handle the case where t=0 (avoid division by zero)
    % The sinc function already handles this correctly
    
    % FIR filter delay = (N-1)/2, N-length of the filter
    filter_delay = (length(p)-1)/2;
end
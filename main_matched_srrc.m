clear; close all; clc;
rng(1);

%% Parameters 
L     = 4;        % Upsampling factor
beta  = 0.3;      % roll-off factor
Nsym  = 8;        % SRRC span in symbols
Nbits = 1e5;      % number of bits for BER simulation 
EbN0dB_vec = 0:20;   % for BER curve
EbN0dB_eye = 30;     % for eye diagram 

% Q-function 
qfunc = @(x) 0.5*erfc(x/sqrt(2));

%% (1) Generate random bits d[k] 
d = randi([0 1], 1, Nbits);

%% (2) NRZ encoding 
a = 2*d - 1;   

%% (3) Upsample by L 
u = upsample(a, L);   

%% (4) Design SRRC pulse shaping filter
[p, t] = srrcFunction(L, Nsym, beta);     
delay_one = (length(p)-1)/2;             
totaldelay = 2*delay_one;

fprintf('SRRC length = %d samples\n', length(p));
fprintf('One-filter delay = %d samples = %.2f symbols\n', delay_one, delay_one/L);
fprintf('Total delay (Tx+Rx) = %d samples = %.2f symbols\n\n', totaldelay, totaldelay/L);

%% (5) Tx filtering (pulse shaping) 
s = conv(u, p);  

%%  (6) Plot samples before/after SRRC 
figure;
subplot(2,1,1);
stem(u(1:80), 'filled'); grid on;
title('Before SRRC (Upsampled NRZ sequence u[n])');
xlabel('n'); ylabel('Amplitude');

subplot(2,1,2);
plot(s(1:200)); grid on;
title('After SRRC pulse shaping s[n]');
xlabel('n'); ylabel('Amplitude');

%% (7)(8)(9)(11)(12)(13) BER Simulation 
ber_sim = zeros(size(EbN0dB_vec));

g = p;

k_bits_per_sym = 1; 

for ii = 1:length(EbN0dB_vec)
    EbN0dB = EbN0dB_vec(ii);

    snr_dB = EbN0dB + 10*log10(k_bits_per_sym) - 10*log10(L);

    Ps = mean(abs(s).^2);
    Pn = Ps / (10^(snr_dB/10));
    w  = sqrt(Pn) * randn(size(s));  

    r = s + w;   

    % (8) Matched filter
    y = conv(r, g);   

    % (9)  show before/after matched filter for ONE Eb/N0
    if EbN0dB == 10
        figure;
        subplot(2,1,1);
        plot(r(1:200)); grid on;
        title('Before matched filter r[n] (at Eb/N0=10 dB)');
        xlabel('n'); ylabel('Amplitude');

        subplot(2,1,2);
        plot(y(1:200)); grid on;
        title('After matched filter y[n]');
        xlabel('n'); ylabel('Amplitude');
    end

    % (11) Downsample at correct sampling instants
    
    y_samp = y(totaldelay+1 : L : (end-totaldelay));

    %
    y_samp = y_samp / L;

    % (12) Decode and compute BER
    d_hat = (y_samp >= 0);          % hard decision
    d_ref = d(1:length(d_hat));     % align length

    ber_sim(ii) = mean(d_hat ~= d_ref);
end

% (13) Theoretical BER for BPSK in AWGN
EbN0lin = 10.^(EbN0dB_vec/10);
ber_th  = qfunc(sqrt(2*EbN0lin));

figure;
semilogy(EbN0dB_vec, ber_th, 'LineWidth', 2); hold on;
semilogy(EbN0dB_vec, ber_sim, 'o', 'LineWidth', 2);
grid on;
xlabel('E_b/N_0 (dB)');
ylabel('BER');
title('Theoretical vs Simulated BER (BPSK + SRRC + Matched Filter)');
legend('Theoretical', 'Simulated');

%% (14) Eye diagram @ MF output (3 symbols, 100 traces, Eb/N0=30 dB) 

snr_dB_eye = EbN0dB_eye + 10*log10(k_bits_per_sym) - 10*log10(L);
Ps = mean(abs(s).^2);
Pn = Ps / (10^(snr_dB_eye/10));
w_eye = sqrt(Pn) * randn(size(s));
r_eye = s + w_eye;

y_eye = conv(r_eye, g);
x_eye = y_eye / L;     

nTraces  = 100;
nSamples = 3*L;        

figure;
plotEyeDiagram(x_eye, L, nSamples, totaldelay, nTraces);
title(sprintf('Eye diagram (Eb/N0=%d dB, \\beta=%.1f)', EbN0dB_eye, beta));
grid on;

%%  (15) Eye diagram for different betas 
betas = [0.3 0.5 0.8 1.0];

for b = betas
    [pB, ~] = srrcFunction(L, Nsym, b);
    gB = pB;

    delay_oneB  = (length(pB)-1)/2;
    totaldelayB = 2*delay_oneB;

    sB = conv(u, pB);

    % noise @ Eb/N0=30 dB
    snr_dB_eye = EbN0dB_eye + 10*log10(k_bits_per_sym) - 10*log10(L);
    PsB = mean(abs(sB).^2);
    PnB = PsB / (10^(snr_dB_eye/10));
    wB  = sqrt(PnB) * randn(size(sB));
    rB  = sB + wB;

    yB  = conv(rB, gB);
    xB  = yB / L;

    figure;
    plotEyeDiagram(xB, L, nSamples, totaldelayB, nTraces);
    title(sprintf('Eye diagram (Eb/N0=%d dB, \\beta=%.1f)', EbN0dB_eye, b));
    grid on;
end

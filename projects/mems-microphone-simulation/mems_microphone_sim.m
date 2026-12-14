%% MEMS Capacitive Microphone - Lumped-Parameter Simulation
% Author : Abinash Adhikari
% Note   : 2026 re-implementation of my earlier MEMS microphone coursework
%          (the original MATLAB/Simulink files were not kept).
%
% What this script does
%   1. Derives the mechanical model of a circular polysilicon diaphragm
%      (stiffness, effective mass) from plate theory.
%   2. Adds the air in the back volume (acoustic spring), the backplate
%      damping and the electrostatic spring of the bias voltage.
%   3. Checks pull-in (the bias voltage at which the diaphragm collapses).
%   4. Computes the frequency response and the sensitivity in dBV/Pa.
%   5. Estimates the noise floor and the signal-to-noise ratio (SNR).
%   6. Runs a nonlinear time-domain simulation (ode45) to find the
%      distortion (THD) at loud sound levels.
%
% Uses only core MATLAB (no toolboxes). Also runs in GNU Octave.

clear; close all; clc;

%% 1) Parameters ----------------------------------------------------------
% Diaphragm (polysilicon, clamped circular plate)
a     = 0.5e-3;      % radius                       [m]
h     = 1.0e-6;      % thickness                    [m]
E     = 160e9;       % Young's modulus              [Pa]
nu    = 0.22;        % Poisson's ratio              [-]
rho   = 2330;        % density                      [kg/m^3]

% Air and package
rho0  = 1.2;         % air density                  [kg/m^3]
c0    = 343;         % speed of sound               [m/s]
Vback = 3e-9;        % back volume (3 mm^3)         [m^3]
zeta  = 0.35;        % damping ratio set by the perforated backplate [-]
f_vent = 30;         % low-frequency roll-off from the pressure vent  [Hz]

% Electrical (capacitive read-out)
eps0  = 8.854e-12;   % permittivity of air          [F/m]
g0    = 4e-6;        % diaphragm-backplate air gap  [m]
Vb    = 8;           % bias voltage                 [V]
Cp    = 1e-12;       % parasitic capacitance        [F]
en_amp = 15e-9;      % preamp input voltage noise   [V/sqrt(Hz)]

kB = 1.380649e-23; T = 300;   % Boltzmann constant, temperature [K]
p_ref = 20e-6;                % 0 dB SPL reference pressure     [Pa]

%% 2) Mechanical model of the diaphragm ------------------------------------
% Bending stiffness of a thin plate
D = E*h^3/(12*(1-nu^2));
A = pi*a^2;                          % diaphragm area

% Clamped plate under uniform pressure p:  w(r) = w0*(1 - r^2/a^2)^2,
% with w0 = p*a^4/(64*D). The average deflection is w0/3, so the plate acts
% like a piston of area A with stiffness:
k_mech = 192*pi*D/a^2;               % [N/m]

% Kinetic energy of that mode shape gives the effective mass (9/5 of the
% real plate mass when referred to the average deflection):
m_eff = 9/5 * rho*h*A;               % [kg]

% Air trapped in the back volume is compressed -> an extra spring:
k_air = rho0*c0^2*A^2/Vback;         % [N/m]

% The bias voltage pulls the plate toward the backplate. Linearised, this
% is a NEGATIVE spring ("electrostatic spring softening"):
k_el  = -eps0*A*Vb^2/g0^3;           % [N/m]

k_tot = k_mech + k_air + k_el;
c     = 2*zeta*sqrt(k_tot*m_eff);    % damping coefficient [N*s/m]
f0    = sqrt(k_tot/m_eff)/(2*pi);    % resonance frequency  [Hz]

% Pull-in voltage (parallel-plate model): above this the plate collapses
V_pi = sqrt(8*(k_mech + k_air)*g0^3/(27*eps0*A));

C0 = eps0*A/g0;                      % rest capacitance

fprintf('--- Lumped model ---------------------------------\n');
fprintf('Effective mass         m   = %.3g kg\n', m_eff);
fprintf('Diaphragm stiffness    k_m = %.1f N/m\n', k_mech);
fprintf('Back-volume stiffness  k_a = %.1f N/m\n', k_air);
fprintf('Electrostatic spring   k_e = %.1f N/m\n', k_el);
fprintf('Resonance frequency    f0  = %.1f kHz\n', f0/1e3);
fprintf('Rest capacitance       C0  = %.2f pF\n', C0*1e12);
fprintf('Pull-in voltage        Vpi = %.1f V  (bias = %.0f%% of Vpi)\n', ...
        V_pi, 100*Vb/V_pi);
if Vb >= V_pi
    error('Bias voltage is above pull-in: the diaphragm would collapse.');
end

%% 3) Frequency response and sensitivity -----------------------------------
% Equation of motion (x = average deflection toward the backplate):
%     m*x'' + c*x' + k*x = A*p(t)
% Laplace transform, s = j*2*pi*f:
%     X/P = A / (m*s^2 + c*s + k)
% Constant-charge read-out: v = Vb*x/g0, reduced by the capacitive divider
% formed with the parasitic capacitance Cp.
% The vent adds a first-order high-pass at f_vent.
f  = logspace(log10(10), log10(100e3), 2000);
s  = 1j*2*pi*f;
Hx = A ./ (m_eff*s.^2 + c*s + k_tot);          % [m/Pa]
Hvent = s ./ (s + 2*pi*f_vent);                % vent high-pass
Hv = (Vb/g0) * (C0/(C0+Cp)) * Hx .* Hvent;     % [V/Pa]

[~, i1k] = min(abs(f-1e3));
S_1k   = abs(Hv(i1k));                         % sensitivity at 1 kHz
S_dBV  = 20*log10(S_1k);                       % [dBV/Pa]
fprintf('\n--- Sensitivity -----------------------------------\n');
fprintf('Sensitivity @ 1 kHz    = %.1f mV/Pa = %.1f dBV/Pa\n', S_1k*1e3, S_dBV);

figure('Name','Frequency response');
subplot(2,1,1);
semilogx(f, 20*log10(abs(Hv)/S_1k), 'LineWidth', 1.5); grid on;
ylabel('Response re 1 kHz [dB]'); title('MEMS microphone frequency response');
xlim([10 100e3]); ylim([-30 25]);
subplot(2,1,2);
semilogx(f, angle(Hv)*180/pi, 'LineWidth', 1.5); grid on;
xlabel('Frequency [Hz]'); ylabel('Phase [deg]'); xlim([10 100e3]);
saveas(gcf, 'frequency_response.png');

%% 4) Noise and SNR -------------------------------------------------------
% (a) Thermo-mechanical (Brownian) noise: the damper that removes energy
%     also injects random force (fluctuation-dissipation theorem).
%     Force PSD = 4*kB*T*c  ->  equivalent input pressure PSD = 4*kB*T*c/A^2
Sp_mech = 4*kB*T*c/A^2 * ones(size(f));                % [Pa^2/Hz]
% (b) Preamplifier voltage noise, referred back to the input pressure
Sp_amp  = en_amp^2 ./ abs(Hv).^2;                      % [Pa^2/Hz]
Sp_tot  = Sp_mech + Sp_amp;

% A-weighting curve (IEC 61672) - how the ear perceives noise
f2 = f.^2;
RA = (12194^2*f2.^2) ./ ((f2+20.6^2).*sqrt((f2+107.7^2).*(f2+737.9^2)).*(f2+12194^2));
WA = (RA/RA(i1k)).^2;                                  % power weighting, 0 dB at 1 kHz

band = (f >= 20) & (f <= 20e3);
p_n_A  = sqrt(trapz(f(band), Sp_tot(band).*WA(band)));  % A-weighted noise [Pa]
EIN_dB = 20*log10(p_n_A/p_ref);                          % equivalent input noise
SNR    = 94 - EIN_dB;                                    % 94 dB SPL = 1 Pa reference

fprintf('\n--- Noise -----------------------------------------\n');
fprintf('Equivalent input noise = %.1f dBA SPL\n', EIN_dB);
fprintf('SNR (94 dB SPL, A-wt.) = %.1f dB\n', SNR);

figure('Name','Noise');
loglog(f, sqrt(Sp_mech)*1e6, f, sqrt(Sp_amp)*1e6, f, sqrt(Sp_tot)*1e6, 'LineWidth', 1.5);
grid on; xlim([20 20e3]);
xlabel('Frequency [Hz]'); ylabel('Input-referred noise [\muPa/\surdHz]');
legend('Acoustic/mechanical (Brownian)', 'Preamplifier', 'Total', 'Location', 'northeast');
title(sprintf('Noise floor: %.1f dBA SPL, SNR = %.1f dB', EIN_dB, SNR));
saveas(gcf, 'noise.png');

%% 5) Nonlinear time-domain simulation and distortion ----------------------
% The real electrostatic force is nonlinear: F_e = eps0*A*Vb^2 / (2*(g0-x)^2)
% so loud sounds produce harmonics. We solve the full equation with ode45:
%     m*x'' + c*x' + (k_mech + k_air)*x = A*p(t) + F_e(x) - F_e(x_s)
% where x_s is the static deflection caused by the bias alone.
k_lin = k_mech + k_air;
Fe = @(x) eps0*A*Vb^2 ./ (2*(g0 - x).^2);
x_s = fzero(@(x) k_lin*x - Fe(x), [0 g0/3]);   % static operating point
fprintf('\n--- Static operating point --------------------------\n');
fprintf('Bias pulls diaphragm by %.0f nm (%.1f%% of the gap)\n', x_s*1e9, 100*x_s/g0);

f_sig  = 1e3;                        % 1 kHz test tone
SPLs   = [94 110 120 130];           % sound pressure levels to test [dB SPL]
fs     = 400e3;                      % output sample rate
n_per  = 20;                         % periods kept for the FFT (after settling)
t_end  = (10 + n_per)/f_sig;
tt     = (0:1/fs:t_end).';
THD    = zeros(size(SPLs));
opts   = odeset('RelTol',1e-8,'AbsTol',1e-14,'MaxStep',1/(40*f_sig));

figure('Name','Time response');
for n = 1:numel(SPLs)
    P0  = p_ref*10^(SPLs(n)/20)*sqrt(2);         % peak pressure [Pa]
    % ramp the tone in over 2 periods to avoid a start-up transient
    p   = @(t) P0*sin(2*pi*f_sig*t).*min(t*f_sig/2, 1);
    rhs = @(t,y) [y(2);
                  (A*p(t) + Fe(x_s + y(1)) - Fe(x_s) - k_lin*y(1) - c*y(2))/m_eff];
    [~, y] = ode45(rhs, tt, [0 0], opts);
    x  = y(:,1);
    v  = (Vb/g0)*(C0/(C0+Cp))*x;                 % output voltage

    % THD from the last n_per whole periods (steady state)
    seg = v(end-round(n_per*fs/f_sig)+1:end);
    Y   = abs(fft(seg));
    % The window holds exactly n_per periods, so harmonic h sits in
    % FFT bin h*n_per + 1 (MATLAB indexing starts at 1).
    fund = Y(n_per + 1);                         % 1 kHz
    harm = Y((2:5)*n_per + 1);                   % 2nd..5th harmonics
    THD(n) = 100*sqrt(sum(harm.^2))/fund;

    if n == 1 || n == numel(SPLs)
        idx = tt > t_end - 3/f_sig;
        subplot(2,1,1 + (n > 1));
        plot((tt(idx)-tt(find(idx,1)))*1e3, v(idx)*1e3, 'LineWidth', 1.5); grid on;
        ylabel('Output [mV]');
        title(sprintf('1 kHz tone at %d dB SPL  (THD = %.3f %%)', SPLs(n), THD(n)));
        fprintf('Peak output at %d dB SPL = %.1f mV\n', SPLs(n), max(abs(seg))*1e3);
    end
end
xlabel('Time [ms]');
saveas(gcf, 'time_response.png');

fprintf('\n--- Distortion (1 kHz tone) ------------------------\n');
for n = 1:numel(SPLs)
    fprintf('%3d dB SPL : THD = %.4f %%\n', SPLs(n), THD(n));
end

%% 6) Design study: bias voltage trade-off ----------------------------------
% Higher bias -> more sensitive, but closer to pull-in (less stable).
Vb_sweep = linspace(1, 0.95*V_pi, 60);
S_sweep  = zeros(size(Vb_sweep)); f0_sweep = S_sweep;
for n = 1:numel(Vb_sweep)
    kt = k_lin - eps0*A*Vb_sweep(n)^2/g0^3;
    S_sweep(n)  = (Vb_sweep(n)/g0)*(C0/(C0+Cp))*A/kt;   % low-frequency sensitivity
    f0_sweep(n) = sqrt(kt/m_eff)/(2*pi);
end
figure('Name','Bias sweep');
subplot(2,1,1);
plot(Vb_sweep, 20*log10(S_sweep), 'LineWidth', 1.5); grid on; hold on;
plot(Vb, S_dBV, 'ro', 'MarkerFaceColor', 'r');
ylabel('Sensitivity [dBV/Pa]'); title('Effect of bias voltage');
subplot(2,1,2);
plot(Vb_sweep, f0_sweep/1e3, 'LineWidth', 1.5); grid on;
xlabel('Bias voltage [V]'); ylabel('Resonance f_0 [kHz]');
saveas(gcf, 'bias_sweep.png');

fprintf('\nDone. Plots saved as PNG files in the current folder.\n');

%Created By Caleb Dammann
ageMidpoints = [27.5, 32.5, 37.5, 42.5, 47.5, 52.5, 57.5,62.5, 67.5, 72.5, 77.5, 82.5, 92.5];
crudeRates = [88.6,130.9,151.7,202.8,244.1,368.5,560.7, 832.8,1182.7,1770,2883.3,5084.6, 13599.7];
pop_count = [582450, 630984, 628990, 620678, 581307, 613073, 628274, 623443, 534955, 415470, 313044, 198422, 188446];

mu_observed = crudeRates/100000;
Gomp_Mak = @(p,x) p(1) + p(2) * p(3).^x;
p0 = [0.0007, 0.00004, 1.1];
options = optimoptions('lsqcurvefit', 'Display', 'off');
p_hat = lsqcurvefit(Gomp_Mak, p0, ageMidpoints, mu_observed, [0,0,1], [0.1,0.1,2], options);

fprintf('New Jersey 2023 Gompertz-Makeham Parameters \n');
fprintf('A: %.4f, B: %.4f, c: %.4f\n', p_hat(1), p_hat(2), p_hat(3));

n_simulations = 1000;
dt = 1/12; 
T = 30; 
timeVector = 0:dt:T; 
nSteps = length(timeVector);
a_interest = 0.3; 
b_interest = 0.045; 
sig_interest = 0.018; 
Assured_sum = 100000; 

function v0 = Premium_calculation(P, p_hat, delta, S, Age_issued, timeVector, dt)
    steps = length(timeVector);
    v_temp = zeros(1, steps);
    v_temp(steps) = 0;
    for t = steps:-1:2
        age = Age_issued + timeVector(t);
        mu = p_hat(1) + p_hat(2) * p_hat(3)^age;
        dV = delta*v_temp(t) + P - mu*(S - v_temp(t));
        v_temp(t-1) = v_temp(t) - dt*dV;
    end
    v0 = v_temp(1);
end

ages_to_test = [30, 45, 60]; 
colors = {'b', 'r', 'g'}; 
figure('Position', [100, 100, 1000, 800]);

for a_idx = 1:length(ages_to_test)
    Age_issued = ages_to_test(a_idx);
    
    calc_v0 = @(P) Premium_calculation(P, p_hat, b_interest, Assured_sum, Age_issued, timeVector, dt);
    Premium = fzero(calc_v0, 1350); 
    
    fprintf('\nResults for Age Issued: %d\n', Age_issued);
    fprintf('Calculated Fair Annual Premium: $%.2f\n', Premium);

    V = zeros(n_simulations, nSteps); 
    delta = zeros(n_simulations, nSteps);
    delta(:,1) = 0.035; 

    for i = 1:n_simulations
        for t = 1:nSteps-1
            dw = sqrt(dt)*randn(); 
            delta(i,t+1) = delta(i,t) + a_interest*(b_interest-delta(i,t))*dt + sig_interest*dw;
        end
        
        V(i,nSteps) = 0; 
        for t = nSteps:-1:2
            age_at_time = Age_issued + timeVector(t);
            mu_time = p_hat(1) + p_hat(2) * p_hat(3)^age_at_time;
            dV_dt = delta(i,t)*V(i,t) + Premium - mu_time*(Assured_sum - V(i,t));
            V(i,t-1) = V(i,t) - dt*dV_dt; 
        end 
    end

    subplot(2,1,1);
    plot(timeVector, mean(V), colors{a_idx}, 'LineWidth', 2, 'DisplayName', ['Age ', num2str(Age_issued)]);
    hold on;
    
    subplot(2,1,2);
    V0_dist = V(:, 1);
    histogram(V0_dist, 40, 'FaceAlpha', 0.4, 'FaceColor', colors{a_idx}, 'EdgeColor', 'none', 'DisplayName', ['Age ', num2str(Age_issued)]);
    hold on;

    Var_95 = prctile(V0_dist, 95);
    fprintf('Mean Required V0: $%.2f\n', mean(V0_dist));
    fprintf('95%% Value at Risk (VaR): $%.2f\n', Var_95);
end

subplot(2,1,1);
title('Mean Reserve Evolution by Issue Age');
xlabel('Policy Year'); ylabel('Reserve ($)');
legend('show'); grid on;

subplot(2,1,2);
title('Distribution of Required Initial Reserve (V_0)');
xlabel('Initial Value V_0 ($)'); ylabel('Frequency');
legend('show'); grid on;


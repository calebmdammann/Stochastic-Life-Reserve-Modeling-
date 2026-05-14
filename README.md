# Stochastic-Life-Reserve-Modeling-
MATLAB engine for reserving and net premium calculation using Thiele's ODE, using a Gompertz-Makeham mortality model fitted using NJSHAD mortality data with a Vasicek interest rate model for Force of Interest. 

# Model Features

Mortality Modeling: Fits Gompertz-Makeham law to NJSHADS mortality data using non-linear least squares

Fair Premium calculation: Utilizes Numerical root-finding to identify net premiums for various age cohorts

Reserve Valuation: Solves Thiele's Differential Equation numerically using a backward Euler method

Stochastic Force of Interest: Implements a Vasicek Mean-Reverting model and simulates interest paths 1000 times per age cohort

# Run by opening the file in Matlab and running the script to generate comparative analysis graphs for various age cohorts

<img width="1222" height="966" alt="StochasticLifeReserveModelingResults" src="https://github.com/user-attachments/assets/c460c558-2a60-43f9-b258-09ed8e417046" />

# Visualization 

Model shows Mean Reserve Paths for 30-year policy term

Model shows histogram of initial reserve requirements, assessing Value at Risk (VaR)


function [area, translated_ellipse] = ellipseArea(cop_x,cop_y)

% Function Description:
% This function calculates the area of a 95% confidence ellipse based on the input data, represented as x-coordinates (cop_x) and y-coordinates (cop_y). 
% Inputs:
% - cop_x: a vector containing x-coordinates of data points
% - cop_y: a vector containing y-coordinates of data points
% Outputs:
% - area: the area of the calculated confidence ellipse
% - translated_ellipse: the points defining the translated confidence ellipse, centered at the data's mean

% Compute the covariance matrix from the input data
cov_matrix = cov(cop_x, cop_y);

% Compute eigenvectors and eigenvalues of the covariance matrix
[eigenVectors, eigenValues] = eig(cov_matrix);

% Compute the square roots of the eigenvalues (used for semi-axis lengths)
sqrtEigenValues = sqrt(diag(eigenValues));

% Calculate the 95% confidence level scaling factor using chi-squared distribution
confidenceLevel = 0.95;
multiplier = sqrt(chi2inv(confidenceLevel, 2)); % Scaling factor based on chi-squared distribution

% Compute the lengths of the semi-axes of the ellipse
semiAxisLengths = multiplier * sqrtEigenValues;

% Assign semi-axis lengths to variables
% a: length of the major semi-axis
% b: length of the minor semi-axis
a = semiAxisLengths(1);
b = semiAxisLengths(2);

% Compute the area of the ellipse
area = pi * a * b;

% Compute the angle of inclination of the major axis in radians
u = eigenVectors(1, 1);
v = eigenVectors(2, 1);
inclinazioneRadianti = atan2(v, u);

% Calculate the points defining the confidence ellipse
theta = linspace(0, 2 * pi, 100); % Angles from 0 to 2*pi
x_ellipse = a * cos(theta);
y_ellipse = b * sin(theta);

% Rotate the ellipse based on the angle of inclination
R = [cos(inclinazioneRadianti), -sin(inclinazioneRadianti); 
     sin(inclinazioneRadianti),  cos(inclinazioneRadianti)];
rotated_ellipse = R * [x_ellipse; y_ellipse];

% Translate the ellipse to the mean of the input data
translated_ellipse = rotated_ellipse + [mean(cop_x); mean(cop_y)];

end



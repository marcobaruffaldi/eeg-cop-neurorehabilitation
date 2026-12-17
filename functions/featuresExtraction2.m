function [Higuchi, output_lnLk] = featuresExtraction2(segments, klin, kmax)
% Function for feature extraction
%
% INPUTS:
% segments : matrix of dimension N×M where N is the number of segments 
%            and M the length of the segment.
% klin : number of points used for linear fit (default = 6)
% kmax : maximum k value for Higuchi’s fractal dimension computation (default = 18)
%
% OUTPUTS:
% Higuchi : Higuchi’s fractal dimension for each segment
% output_lnLk : log length of curve for each segment

% Set default values if klin and kmax are not provided
if nargin < 2       % nargin è il numero di input nella funzione
    kmax = 18;
    klin = 6;
end

% Initialize output variables
    Higuchi = NaN(size(segments,1),1);
    output_lnLk = NaN(size(segments,1), kmax); % Assuming lnLk has kmax elements
    
    for n = 1 : size(segments,1)
        [~, lnk, lnLk] = hfd(segments(n,:), kmax); % Compute Higuchi’s fractal dimension components
    
        % Linear fit
        p = polyfit(lnk(1:klin), lnLk(1:klin), 1);
        y = p(1)*lnk + p(2);
        
        % Higuchi Fractal Dimension
        Higuchi(n) = p(1);
        
        % Store log length of curve
        output_lnLk(n,:) = lnLk;
    end

end

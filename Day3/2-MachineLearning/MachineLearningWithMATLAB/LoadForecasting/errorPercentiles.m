function errorModel = errorPercentiles(trainY, trainPred, errPctls, respPctls)
% errorPercentiles  Calculate error percentiles over regions of response
%
% Compute a matrix of error percentiles for different ranges of values for
% the response variable. This is useful for characterizing the error
% distribution
%
% errorModel = errorPercentiles(trainY, trainPred, errPctls, respPctls)

% Copyright 2014 The MathWorks, Inc.

if nargin < 3 || isempty(errPctls), errPctls = 0:5:100; end
if nargin < 4, respPctls = 0:5:100; end

trainErr = trainPred - trainY;

respBinEdges = prctile(trainPred, respPctls);
[~,respBinIdx] = histc(trainPred, respBinEdges);
P = zeros(length(respBinEdges)-1, length(errPctls));
for i = 1:length(respBinEdges)-1
    P(i,:) = prctile(trainErr(respBinIdx == i), errPctls);
end

errorModel.Errors = P;
errorModel.RespBinEdges = respBinEdges;
errorModel.RespBinCenters = (respBinEdges(2:end)+respBinEdges(1:end-1))/2;
errorModel.ErrPctls = errPctls;
errorModel.RespPctls = errPctls;
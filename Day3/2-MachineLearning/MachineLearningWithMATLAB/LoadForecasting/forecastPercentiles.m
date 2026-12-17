function [forecastPctl, actualWithin] = forecastPercentiles(testPred, errorModel, testY)
% Generate confidence ranges around point forecast given error percentiles
%
% [forecastPctl, actualWithin] = forecastPercentiles(testPred, errorModel, testY)

% Copyright 2014 The MathWorks, Inc.

[~,respBinIdx] = histc(testPred, [-Inf errorModel.RespBinEdges(2:end-1) Inf]);

forecastPctl = repmat(testPred,1,length(errorModel.ErrPctls));
for i = 1:length(errorModel.ErrPctls)
    forecastPctl(:,i) = testPred + errorModel.Errors(respBinIdx,i);
end
N = ceil(length(errorModel.ErrPctls)/2);

if nargout > 1
    assert(nargin > 2, 'For percent within output, you must also specify the actuals for the forecast period');
    b = zeros(1,N-1);
    for i = 1:N-1
        isIn = testY <= forecastPctl(:,N+i) & testY >= forecastPctl(:,N-i);
        b(i) = sum(isIn)/length(isIn);
    end
    actualWithin = dataset({[(errorModel.ErrPctls(N+1:end) - fliplr(errorModel.ErrPctls(1:N-1)))' b'*100], 'ConfidenceInterval', 'ActualPctWithin'});
end

% % The following is old code. The way this is set up, 
% % forecastPctl(:,[N-k N+k]) == [testCPred(:,k) testPPred(:,k)]
% testPPred = repmat(testPred,1,length(errorModel.ErrPctls));
% testCPred = testPPred;
% for i = 1:10
%     testPPred(:,i) = testPPred(:,i) + abs(errorModel.Errors(respBinIdx,11+i));
%     testCPred(:,i) = testCPred(:,i) - abs(errorModel.Errors(respBinIdx,11-i));
% end
% 
% b = zeros(1,10);
% for i = 1:10
%     isIn = testY <= testPPred(:,i) & testY >=testCPred(:,i);
%     b(i) = sum(isIn)/length(isIn);
% end
% dataset({[(10:10:100)' b'*100], 'Confidence', 'ActualPctWithin'})





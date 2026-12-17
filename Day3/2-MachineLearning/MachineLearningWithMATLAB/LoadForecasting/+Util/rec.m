function [tols, pcts] = rec(err)
% Receiver Error Characteristics
%
% [tols, pcts] = rec(err)

% tols = zeros(size(err));
% pcts = zeros(size(err));

% Copyright 2014 The MathWorks, Inc. 

tols = sort(abs(err));
tols(2:end+1) = tols; tols(1) = 0;
pcts = (0:length(err))/length(err);
[~,idx] = unique(tols,'legacy');
pcts = pcts(idx);

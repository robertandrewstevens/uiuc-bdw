function fanChart(xvals, paths, centerType, prctiles, varargin)
% FANCHART  Create a Fan chart visualization
%
% A fan chart is a plot of time-varying distribution percentiles shown as
% shaded bands around a central line. It is useful for plotting paths of a
% Monte-Carlo simulation
% 
% Syntax
%
% fanChart(xvals, paths, centerType, prctiles, 'param', value, ...)
%
% Inputs:
% xvals - the X-axis values for the data to be visualized. If empty, xvals = 1:size(paths,1)
% paths - a nSteps-by-nTrials matrix of simulated paths. 
% centerType - string 'mean', 'median' or 'mode'

% Copyright 2014 The MathWorks, Inc. 

ip = inputParser;
addParamValue(ip, 'parent', gca, @(x)ishandle(x)&&strcmp(get(x,'type'),'axes'));
addParamValue(ip, 'alpha', 1, @(x)isscalar(x)&&isnumeric(x));
addParamValue(ip, 'colormap', @boeRedMap, @(x)isa(x,'function_handle'));
parse(ip, varargin{:});
results = ip.Results;
parent = results.parent;
alpha = results.alpha;
cmapFun = results.colormap;

if nargin < 3 || isempty(prctiles)
    %prctiles = [5 10 20 35 50 65 80 90 95];
    prctiles = [5:5:95];
end

% Calculate fan chart bands
% Initially we will do this with percentiles
bands = prctile(paths, prctiles, 2);
ncolors = floor(length(prctiles)/2);

%plot(bands)
xplot = xvals([1:end end:-1:1]);
% Create colormap
%col = shadesOfColor(color, ncolors);
col = boeRedMap;

for i = 1:ncolors
    ph(i) = patch(xplot, [bands(:,0+i); flipud(bands(:,end-i+1))]', col(i,:) ,'EdgeColor', col(i,:), 'Parent', parent, 'FaceAlpha', alpha);
end
if mod(size(bands,2),2) % Odd
    % Plot middle percentile
    line(xvals, bands(:,floor(length(prctiles)/2)+1), 'LineWidth', 2, 'Color', 'k', 'Parent', parent);
end


function map = boeRedMap(ncolors)

colors = [254 230 222
    252 211 196
    250 190 171
    248 170 148
    246 151 127
    244 132 108
    243 113 92
    241 91 75
    237 27 46];
map = colors/256;
if nargin > 0
    map = interp1(1:size(map,1), map, 1:ncolors);
end

function map = shadesOfRed(ncolors)
%shades = linspace(.8,0,ncolors);
%shades = log10(linspace(10^(.8),10^(0),ncolors));
shades = log(linspace(exp(.88),exp(.11),ncolors));
%col = zeros(ncolors, 3);
%col(:,1) = shades;
map = repmat(shades(:),1,3);
map(:,1) = 1;

function map = shadesOfColor(color, ncolors)
HSV = rgb2hsv(color);
shades = log(linspace(exp(.11),exp(.88),ncolors));
%shades = linspace(.11,.88,ncolors);
colors = zeros(ncolors, 3);
colors(:,1) = HSV(1);
colors(:,2) = shades;
colors(:,3) = HSV(3);
map = hsv2rgb(colors);
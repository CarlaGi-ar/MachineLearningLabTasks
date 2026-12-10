close all;
clear;
clc;

%load data
load('..\Data\fisheriris.mat');

rng('default');

eva = evalclusters(meas, 'kmeans', 'CalinskiHarabasz', 'KList', 1:6)

%evaluate teh cluster solutions
clust = zeros(size(meas,1),6);
for i=1:6
    clust(:,i) = kmeans(meas,i,'emptyaction','singleton', 'replicate',5);
end
eva = evalclusters(meas, clust, 'CalinskiHarabasz')

%specify clustering algorithm with a function handle 
myfunc = @(X,K)(kmeans(X, K, 'emptyaction','singleton','replicate',5));
eva = evalclusters(meas,myfunc,'CalinskiHarabasz', 'klist',[1:6])

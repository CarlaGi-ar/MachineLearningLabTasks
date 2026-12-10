close all; 
clear;
clc;

rng('default');

%generate 2 data sets 

Mean1 = [-4; -1];
Std1 = std(Mean1);

Mean2 = [3; 4];
Std2 = std(Mean2);

samples = 1000; 

data1 = Std1 * randn(2, samples) + repmat(Mean1, 1, samples);
data2 = Std2 * randn(2, samples) + repmat(Mean2, 1, samples);

%concatenate datasets
trainData = [data1 data2];

%transpose matrix
X = trainData';

%plot original dataset 
figure;
plot(X(:,1),X(:,2),'.');
title 'Randomly Generated Data';


% Apply the clustering.
opts = statset('Display','final');
[idx,C] = kmeans(X,2,'Distance','cityblock',...
    'Replicates',5,'Options',opts);

% Plot the clusters.
figure;
plot(X(idx==1,1),X(idx==1,2),'r.','MarkerSize',12)
hold on
plot(X(idx==2,1),X(idx==2,2),'b.','MarkerSize',12)

%plot the cluster centroids
plot(C(:,1),C(:,2),'kx',...
    'MarkerSize',15,'LineWidth',3) 
legend('Cluster 1','Cluster 2','Centroids',...
    'Location','NW')
title 'Cluster Assignments and Centroids'
hold off

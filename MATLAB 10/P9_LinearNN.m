%Neural network
close all;
clc;
clear

rng(1);

Mean1 = [3; -1];
Sigma1 = [3 4; 4 10];

Mean2 = [-2; -1];
Sigma2 = [3 4; 4 10];

trainingSamples = 1000;
testingSamples = 1000;

[trainingData, trainingTarget] = GenerateGaussianData(trainingSamples, Mean1, Sigma1, Mean2, Sigma2);

[testingData, testingTarget] = GenerateGaussianData(testingSamples, Mean1, Sigma1, Mean2, Sigma2);

%separate the date in classes
trainingData_class1 = trainingData(:, trainingTarget(1,:) == 0);
trainingData_class2 = trainingData(:, trainingTarget(1,:) == 1);

testingData_class1 = testingData(:, testingTarget(1,:) == 0);
testingData_class2 = testingData(:, testingTarget(1,:) == 1);
figure
plot(trainingData_class1(1,:), trainingData_class1(2,:), 'b.', ...
    trainingData_class2(1,:), trainingData_class2(2,:), 'r.');

xlabel('x-value');
ylabel('y-value');
title('Input Training data');
legend('Class 1', 'Class 2', 'Location', 'NW');
grid on;

%plotting data
figure
plot(testingData_class1(1,:), testingData_class1(2,:), 'b.', ...
    testingData_class2(1,:), testingData_class2(2,:), 'r.');

xlabel('x-value');
ylabel('y-value');
title('Input Testing data');
legend('Class 1', 'Class 2', 'Location', 'NW');
grid on;

% Initialize the neural network
mu = 0.0001; % learning rate
W = rand(1,3) - repmat(0.5, 1, 3);
maxIteration = 30;
Error = zeros(1,maxIteration);

% Train the network
for j = 1:maxIteration
    for i = 1:trainingSamples*2

        X = [trainingData(:,i); 1];
        Y = trainingTarget(1,i);
        Yhat = W * X;
        dEdW = (Yhat - Y) * X';
        W = W - mu*dEdW;
        Error(j) = Error(j) + (Y - Yhat).^2;

    end

    Error(j) = Error(j)./(trainingSamples*2);
end

% Visualize Mean Squared Error (MSE)
figure;
plot(Error,'b*-');
xlabel('No. of iterations');
ylabel('Mean Squared Error (MSE)');
title('MSE vs. Iterations');
legend('\mu = 0.0001', 'Location', 'NE');
grid on;

% Testing the network on the testing dataset
Y_testing_GroundTruth = testingTarget(1,:);

X = [testingData; ones(1,testingSamples*2)];

Yhat_testing = W*X;

Idx_Class1 = find(Yhat_testing <= 0.5);
Idx_Class2 = find(Yhat_testing > 0.5);

Y_testing_Predicted = zeros(1,testingSamples*2);
Y_testing_Predicted(1,Idx_Class2) = 1;

ErrorCount = sum(abs(Y_testing_GroundTruth - Y_testing_Predicted));

Accuracy = ((testingSamples*2) - ErrorCount) ./ (testingSamples*2);
Accuracy = Accuracy * 100;

display(Accuracy);

%visualize the classifier results
figure;
plot(testingData(1,Idx_Class1), testingData(2,Idx_Class1), 'b.', ...
    testingData(1,Idx_Class2), testingData(2,Idx_Class2), 'r.');

xlabel('x-value');
ylabel('y-value');

str = sprintf('Testing Data after Classification (Accuracy = %.1f%%)', Accuracy);
title(str);

legend('Class 1', 'Class 2', 'Location', 'NW');
grid on;

% Confusion Matrix
C = confusionmat(Y_testing_GroundTruth,Y_testing_Predicted);

figure
confusionchart(C)

TN = C(2,2)
TP = C(1,1)
FN = C(1,2)
FP = C(2,1)

%ROC Sensitivity and Specificity
figure
plotroc(Y_testing_GroundTruth,Y_testing_Predicted);

Sensitivity_recall = TP/(TP+FN)*100
Specificity = TN/(TN+FP)*100
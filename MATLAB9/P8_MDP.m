close all; 
clear;
clc;

%create MDP model
 
MDP = createMDP(8,["up";"down"]);

% State 1
MDP.T(1,2,1) = 1;   % from 1, to 2, with action 1 (up): probability 1
MDP.R(1,2,1) = 3;   % reward for that move
MDP.T(1,3,2) = 1;   % from 1, to 3, with action 2 (down)
MDP.R(1,3,2) = 1;

% State 2 transition and reward
MDP.T(2,4,1) = 1;
MDP.R(2,4,1) = 2;
MDP.T(2,5,2) = 1;
MDP.R(2,5,2) = 1;
% State 3 transition and reward
MDP.T(3,5,1) = 1;
MDP.R(3,5,1) = 2;
MDP.T(3,6,2) = 1;
MDP.R(3,6,2) = 4;
% State 4 transition and reward
MDP.T(4,7,1) = 1;
MDP.R(4,7,1) = 3;
MDP.T(4,8,2) = 1;
MDP.R(4,8,2) = 2;
% State 5 transition and reward
MDP.T(5,7,1) = 1;
MDP.R(5,7,1) = 1;
MDP.T(5,8,2) = 1;
MDP.R(5,8,2) = 9;
% State 6 transition and reward
MDP.T(6,7,1) = 1;
MDP.R(6,7,1) = 5;
MDP.T(6,8,2) = 1;
MDP.R(6,8,2) = 1;
% State 7 transition and reward
MDP.T(7,7,1) = 1;
MDP.R(7,7,1) = 0;
MDP.T(7,7,2) = 1;
MDP.R(7,7,2) = 0;

% State 8 transition and reward
MDP.T(8,8,1) = 1;
MDP.R(8,8,1) = 0;
MDP.T(8,8,2) = 1;
MDP.R(8,8,2) = 0;

MDP.TerminalStates = ["s7";"s8"];

env = rlMDPEnv(MDP);     % make it an RL environment
env.ResetFcn = @() 1;    % every episode starts at state 1
rng(0);                  % same results each run


%create Q-learning agent
obsInfo = getObservationInfo(env);   % what the agent can see: the 8 states
actInfo = getActionInfo(env);        % what it can do: up / down
qTable  = rlTable(obsInfo, actInfo); % empty table: 8 rows × 2 columns
qFunction = rlQValueFunction(qTable, obsInfo, actInfo);
qOptions = rlOptimizerOptions("LearnRate",1);

agentOpts = rlQAgentOptions;
agentOpts.DiscountFactor = 1;
agentOpts.EpsilonGreedyExploration.Epsilon = 0.9;
agentOpts.EpsilonGreedyExploration.EpsilonDecay = 0.01;
agentOpts.CriticOptimizerOptions = qOptions;

qAgent = rlQAgent(qFunction,agentOpts);

%train Q-learning agent
trainOpts = rlTrainingOptions;
trainOpts.MaxStepsPerEpisode = 50;
trainOpts.MaxEpisodes = 500;
trainOpts.StopTrainingCriteria = "AverageReward";
trainOpts.StopTrainingValue = 13;
trainOpts.ScoreAveragingWindowLength = 30;

doTraining = true;

if doTraining
    % Train the agent
    trainingStats = train(qAgent,env,trainOpts);
else
    % Load pretrained agent
    load('genericMDPQAgent.mat','qAgent');
end

%validate Q-learning results
Data = sim(qAgent, env);
cumulativeReward = sum(Data.Reward)
QTable = getLearnableParameters(getCritic(qAgent));
QTable{1}

% Theoretical optimal Q-values
TrueTableValues = [13,12;5,10;11,9;3,2;1,9;5,1;0,0;0,0]

% Calculate the difference between learned and optimal Q-values
Difference = QTable{1} - TrueTableValues

% Compare learned and optimal policies
[~, LearnedPolicy] = max(QTable{1}, [], 2);
[~, OptimalPolicy] = max(TrueTableValues, [], 2);

[LearnedPolicy, OptimalPolicy]
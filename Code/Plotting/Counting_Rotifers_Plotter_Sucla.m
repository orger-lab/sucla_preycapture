%%%%%% This is a code to load a table with processed prey capture data and
%%%%%% make plots and counts fish per age.
%%%%%% Writen by Pedro Tomás

%% Set data location
Master_folder = 'D:\Prey_Capture\'; % C:\Users\orger\Desktop\Prey_Capture\
Experiment = 'Sucla';
Processed_data_folder = 'Processed_Data';
Processed_data_list = dir(fullfile(Master_folder,Experiment,Processed_data_folder));
Main_path = fullfile(Master_folder,Experiment);
Processed_data_path = fullfile(Master_folder,Experiment,Processed_data_folder);
Processed_Files = setdiff({Processed_data_list.name},{'.','..'});
Processed_Files = Processed_Files';

%% Set camera frame rate, bin size, flags for plotting, flag for counting fish, flag and bin size for statistics, and independent vars
% plot_flag(1) -> plot the rotifers count throughout experiment for each fish on the data set individually
% plot_flag(2) -> plot the avg number of rotifers throughout experiment in time bins for each fish on the data set individually
% plot_flag(3) -> plot the avg number of rotifers and avg number of rotifers eaten by WT, HET and MUT fish
% plot_flag(4) -> plot the avg number of rotifers eaten overtime for per genotype, with individual fish traces
% plot_flag(5) -> plot the avg number of rotifers eaten overtime and individual fish traces, for each genotype individually
% plot_flag(6) -> plot bar graph for rotifers eaten after 15min by pool of wt and hes, and muts
plot_flag = [false false true false false false];
Camera_FrameRate = 700;
Time_bin = 30; % in seconds
counting_flag = true; % set to true to count number of fish per genotype
stats_flag = false; % set to true to run simples statistics on the number of rotifers at beginning and end for each species and age
stats_bin = 20; % bin size to use for averaging values in the beginning and end of rotifers contings, for KS-Test
Max_rotifer_number = 60; % for plotting

%% Load Data Table
load(fullfile(Main_path,Processed_data_folder,Processed_Files{1}))
if exist('Table', 'var')
    PreyCapture_dataTable = Table;
    clear Table
end

%% Play a little with data
% Make subtable
SubTable_Sucla = PreyCapture_dataTable(PreyCapture_dataTable.Species == "Sucla",:);
SubTable_Rotifers = PreyCapture_dataTable(PreyCapture_dataTable.Species == "Rotifers",:);

% Add extra column with Genotype information -> update the list below!!!
% 0 - WT; 1 - HET; 2 - MUTANT
SubTable_Sucla.Genotype(1:size(SubTable_Sucla,1)) = 0;
WT_fish_list = [1 2 3 7 13 17 19 31 34 39 41 44 51 56 59 63 64 70];
HET_fish_list = [4 6 8 11 12 14 16 20 24 25 26 27 28 30 32 33 35 ...
    37 38 40 42 45 47 48 49 50 52 53 57 58 60 65 66 68 69];
MUT_fish_list = [5 9 10 15 18 21 22 23 29 36 43 46 54 55 61 62 67];
for i = 1:size(SubTable_Sucla,1)
    if ismember(i, WT_fish_list)
        SubTable_Sucla.Genotype(i) = 0;
    elseif ismember(i, HET_fish_list)
        SubTable_Sucla.Genotype(i) = 1;
    elseif ismember(i, MUT_fish_list)
        SubTable_Sucla.Genotype(i) = 2;
    end
end

% Get limiting size for data matrix from table
Limiting_sizeZ = cellfun(@numel,SubTable_Sucla.Rotifers_Count);
Limiting_sizeZ = max(Limiting_sizeZ);
Limiting_sizeR = cellfun(@numel,SubTable_Rotifers.Rotifers_Count);
Limiting_sizeR = max(Limiting_sizeR);
% Limiting_size = cellfun(@(x) size(x,2),PreyCapture_dataTable.Rotifers_Count);

% Make matrices to get fish data
Sucla = nan(size(SubTable_Sucla,1),Limiting_sizeZ);
WildType = nan(size(find(SubTable_Sucla.Genotype == 0),1),Limiting_sizeZ);
Heterozigous = nan(size(find(SubTable_Sucla.Genotype == 1),1),Limiting_sizeZ);
Mutant = nan(size(find(SubTable_Sucla.Genotype == 2),1),Limiting_sizeZ);
Rotifers = nan(size(SubTable_Rotifers,1),Limiting_sizeR);
counter1 = 1;
counter2 = 1;

% Find each species and rotifers in table and store counts in matrix
for i = 1:size(PreyCapture_dataTable,1)
    Species = PreyCapture_dataTable.Fish_FileName{i};
    String = strsplit(Species,'_');
    String = String{2};
    if strcmp(String,'Sucla')
        Sucla(counter1,1:size(PreyCapture_dataTable.Rotifers_Count{i},2)) = PreyCapture_dataTable.Rotifers_Count{i};
        counter1 = counter1 + 1;
    elseif strcmp(String,'Rotifers')
        Rotifers(counter2,1:size(PreyCapture_dataTable.Rotifers_Count{i},2)) = PreyCapture_dataTable.Rotifers_Count{i};
        counter2 = counter2 + 1;
    end
end

% Find wt, het and mut and store rotifers counts in matrix
counter1 = 1;
counter2 = 1;
counter3 = 1;
for i = 1:size(SubTable_Sucla,1)
    if SubTable_Sucla.Genotype(i) == 0
        WildType(counter1,1:size(SubTable_Sucla.Rotifers_Count{i},2)) = SubTable_Sucla.Rotifers_Count{i};
        counter1 = counter1 + 1;
    elseif SubTable_Sucla.Genotype(i) == 1
        Heterozigous(counter2,1:size(SubTable_Sucla.Rotifers_Count{i},2)) = SubTable_Sucla.Rotifers_Count{i};
        counter2 = counter2 + 1;
    elseif SubTable_Sucla.Genotype(i) == 2
        Mutant(counter3,1:size(SubTable_Sucla.Rotifers_Count{i},2)) = SubTable_Sucla.Rotifers_Count{i};
        counter3 = counter3 + 1;
    end
end

% Trim data to match the number of frames present in the rotifers
Sucla(:,901:end) = [];
WildType(:,901:end) = [];
Heterozigous(:,901:end) = [];
Mutant(:,901:end) = [];
    
% Get average rotifer control count in percentage
RotifersAVG = nanmean(Rotifers);
onehundreth_value = RotifersAVG(1);
RotifersAVG(1) = 100;
for g = 2:length(RotifersAVG)
    RotifersAVG(g) = (RotifersAVG(g)*100)/onehundreth_value;
end
RotifersAVG(901:905) = [];

% Calculate average rotifers eaten by each genotype
WildType_rotifs = nanmean(WildType,1);
Heterozigous_rotifs = nanmean(Heterozigous,1);
Mutant_rotifs = nanmean(Mutant,1);

% Get average rotifers eaten in percentage for WildType fish
WildType_rotifs_percent = zeros(1,length(WildType_rotifs));
Adjust_firstvals = nanmean(WildType_rotifs(1:5));
onehundreth_value = WildType_rotifs >= Adjust_firstvals;
other = find(WildType_rotifs < Adjust_firstvals);
WildType_rotifs_percent(onehundreth_value) = 100;
for i = 1:length(other)
    WildType_rotifs_percent(other(i)) = (WildType_rotifs(other(i))*100)/Adjust_firstvals;
end

% Get average rotifers eaten in percentage for Heterozigous fish
Heterozigous_rotifs_percent = zeros(1,length(Heterozigous_rotifs));
Adjust_firstvals = nanmean(Heterozigous_rotifs(1:5));
onehundreth_value = Heterozigous_rotifs >= Adjust_firstvals;
other = find(Heterozigous_rotifs < Adjust_firstvals);
Heterozigous_rotifs_percent(onehundreth_value) = 100;
for i = 1:length(other)
    Heterozigous_rotifs_percent(other(i)) = (Heterozigous_rotifs(other(i))*100)/Adjust_firstvals;
end

% Get average rotifers eaten in percentage for Mutant fish
Mutant_rotifs_percent = zeros(1,length(Mutant_rotifs));
Adjust_firstvals = nanmean(Mutant_rotifs(1:5));
onehundreth_value = Mutant_rotifs >= Adjust_firstvals;
other = find(Mutant_rotifs < Adjust_firstvals);
Mutant_rotifs_percent(onehundreth_value) = 100;
for i = 1:length(other)
    Mutant_rotifs_percent(other(i)) = (Mutant_rotifs(other(i))*100)/Adjust_firstvals;
end

% Get time
Images_Frame_Number = SubTable_Rotifers.Images_Frame_Number{1};
Time_seconds = (Images_Frame_Number(1:length(Rotifers)) - Images_Frame_Number(1))/Camera_FrameRate; % Calculate time in seconds
Time_seconds(901:905) = [];

% Sgolayfilter parameters
order = 3;
framelen = 13;

% Color schemes for plotting
ROT_color = [0 0.4470 0.7410];
ROT_fill_color = [0.396 0.729 0.961];
Wt_color = [0.8500 0.3250 0.0980];
Wt_fill_color = [0.89 0.604 0.231];
Het_color = [0.4660 0.6740 0.1880];
Het_fill_color = [0.286 0.961 0.529];
Mut_color = [0.4940 0.1840 0.5560];
Mut_fill_color = [0.651 0.4 0.941];

%% Start plotting
if plot_flag(1)
    for i = 1:size(PreyCapture_dataTable,1)
        Frame_Number = PreyCapture_dataTable.Images_Frame_Number{i};
        Rotifers_Count = PreyCapture_dataTable.Rotifers_Count{i};
        Time_in_seconds = (Frame_Number(1:length(Rotifers_Count)) - Frame_Number(1))/Camera_FrameRate; % Calculate time in seconds
        figure;
        plot(Time_in_seconds,Rotifers_Count);
        ylim([0 Max_rotifer_number+10]);
        xlabel('Time(s)')
        ylabel('Number of rotifers')
        Title = strsplit(PreyCapture_dataTable.Fish_FileName{i},'_');
        title(strcat('Rotifers count throughout experiment',{' '},Title{1},'-',Title{2},'-',Title{3},'dpf-',Title{4},'-',Title{5}))
%         sgtitle('Rotifers count throughout experiment')
    end
end

if plot_flag(2)
    for i = 1:size(PreyCapture_dataTable,1)
        Frame_Number = PreyCapture_dataTable.Images_Frame_Number{i};
        Rotifers_Count = PreyCapture_dataTable.Rotifers_Count{i};
        Time_in_seconds = (Frame_Number(1:length(Rotifers_Count)) - Frame_Number(1))/Camera_FrameRate; % Calculate time in seconds
        for n = 0:round(Time_in_seconds(end)/Time_bin) % Iterate through time according to the time bin size
            Times(n+1) = n*Time_bin; % Make bins
            if Times(n+1) > Time_in_seconds(end)
                Difference = Time_in_seconds(end)-Times(n);
                Times(n+1) = Time_in_seconds(end);
                Average_Rotifers_Count(n+1) = nanmean(Rotifers_Count((Time_in_seconds > n*Difference) & (Time_in_seconds <= (n+1)*Difference))); % Average rotifercount that are within each time bin
            else
                Average_Rotifers_Count(n+1) = nanmean(Rotifers_Count((Time_in_seconds > n*Time_bin) & (Time_in_seconds <= (n+1)*Time_bin))); % Average rotifercount that are within each time bin
            end
        end
        figure;
        plot(Times,Average_Rotifers_Count);
        ylim([0 Max_rotifer_number+10]);
        xlabel(strcat('Time(',num2str(Time_bin),'s bins)'))
        ylabel('Average number of rotifers')
        Title = strsplit(PreyCapture_dataTable.Fish_FileName{i},'_');
        title(strcat('Average number of Rotifer per 10s bins',{' '},Title{1},'-',Title{2},'-',Title{3},'dpf-',Title{4},'-',Title{5}))
%         sgtitle('Average number of Rotifer per 10s bins')
    end
end

if plot_flag(3)
    % Calculate standard deviation and standard error, and build variable for fill in plot
    flip_TimeSeconds = flip(Time_seconds);
    full_x = [Time_seconds,flip_TimeSeconds];
    
    ROT_std = std(Rotifers);
    ROT_std(:,901:end) = [];
    ROT_std = (ROT_std*100)/RotifersAVG(1); % convert the standard deviation values to percentage
    ROT_std1 = RotifersAVG + ROT_std;
    ROT_std2 = RotifersAVG - ROT_std;
    flip_std = flip(ROT_std2);
    full_std_ROT = [ROT_std1,flip_std];
    SEM_ROT = ROT_std/sqrt(size(Rotifers,1));
    SEM_ROT1 = RotifersAVG + SEM_ROT;
    SEM_ROT2 = RotifersAVG - SEM_ROT;
    flip_SEM = flip(SEM_ROT2);
    full_SEM_ROT = [SEM_ROT1,flip_SEM];
    
    WT_std = std(WildType);
    Adjust_firstvals = nanmean(WildType_rotifs(1:5));
    WT_std = (WT_std*100)/Adjust_firstvals; % convert the standard deviation values to percentage
    WT_std1 = WildType_rotifs_percent + WT_std;
    WT_std2 = WildType_rotifs_percent - WT_std;
    flip_std = flip(WT_std2);
    full_std_WT = [WT_std1,flip_std];
    SEM_WT = WT_std/sqrt(size(WildType,1));
    SEM_WT1 = WildType_rotifs_percent + SEM_WT;
    SEM_WT2 = WildType_rotifs_percent - SEM_WT;
    flip_SEM = flip(SEM_WT2);
    full_SEM_WT = [SEM_WT1,flip_SEM];
    
    HET_std = std(Heterozigous);
    Adjust_firstvals = nanmean(Heterozigous_rotifs(1:5));
    HET_std = (HET_std*100)/Adjust_firstvals; % convert the standard deviation values to percentage
    HET_std1 = Heterozigous_rotifs_percent + HET_std;
    HET_std2 = Heterozigous_rotifs_percent - HET_std;
    flip_std = flip(HET_std2);
    full_std_HET = [HET_std1,flip_std];
    SEM_HET = HET_std/sqrt(size(Heterozigous,1));
    SEM_HET1 = Heterozigous_rotifs_percent + SEM_HET;
    SEM_HET2 = Heterozigous_rotifs_percent - SEM_HET;
    flip_SEM = flip(SEM_HET2);
    full_SEM_HET = [SEM_HET1,flip_SEM];
    
    MUT_std = std(Mutant);
    Adjust_firstvals = nanmean(Mutant_rotifs(1:5));
    MUT_std = (MUT_std*100)/Adjust_firstvals; % convert the standard deviation values to percentage
    MUT_std1 = Mutant_rotifs_percent + MUT_std;
    MUT_std2 = Mutant_rotifs_percent - MUT_std;
    flip_std = flip(MUT_std2);
    full_std_MUT = [MUT_std1,flip_std];
    SEM_MUT = MUT_std/sqrt(size(Mutant,1));
    SEM_MUT1 = Mutant_rotifs_percent + SEM_MUT;
    SEM_MUT2 = Mutant_rotifs_percent - SEM_MUT;
    flip_SEM = flip(SEM_MUT2);
    full_SEM_MUT = [SEM_MUT1,flip_SEM];
    
    % Plot
    figure;
    sgf = sgolayfilt(RotifersAVG,order,framelen);
%     fill(full_x,full_std_ROT,ROT_fill_color,'facealpha',0.3,'LineStyle','none')
%     hold on
%     fill(full_x,full_std_WT,Wt_fill_color,'facealpha',0.3,'LineStyle','none')
%     fill(full_x,full_std_HET,Het_fill_color,'facealpha',0.3,'LineStyle','none')
%     fill(full_x,full_std_MUT,Mut_fill_color,'facealpha',0.3,'LineStyle','none')
    fill(full_x,full_SEM_ROT,ROT_fill_color,'facealpha',0.3,'LineStyle','none')
    hold on
    fill(full_x,full_SEM_WT,Wt_fill_color,'facealpha',0.3,'LineStyle','none')
    fill(full_x,full_SEM_HET,Het_fill_color,'facealpha',0.3,'LineStyle','none')
    fill(full_x,full_SEM_MUT,Mut_fill_color,'facealpha',0.3,'LineStyle','none')
    plot(Time_seconds,sgf,'LineWidth',2,'Color',ROT_color);
    plot(Time_seconds,sgolayfilt(WildType_rotifs_percent,order,framelen),'LineWidth',2,'Color',Wt_color);
    plot(Time_seconds,sgolayfilt(Heterozigous_rotifs_percent,order,framelen),'LineWidth',2,'Color',Het_color);
    plot(Time_seconds,sgolayfilt(Mutant_rotifs_percent,order,framelen),'LineWidth',2,'Color',Mut_color);
    ylim([40 120]);
    xlabel('Time(s)')
    ylabel('% of rotifers')
%     legend('STD WildType','STD Heterozigous','STD Mutants','Rotifers AVG','WildType AVG','Heterozigous AVG','Mutant AVG')
    legend('SEM WildType','SEM Heterozigous','SEM Mutants','Rotifers AVG','WildType AVG','Heterozigous AVG','Mutant AVG')
    legend('boxoff')
    title('Average number of Rotifer eaten over time')
end

if plot_flag(4)
    % Plot
    figure;
    sgf = sgolayfilt(RotifersAVG,order,framelen);
    % WildType
    for i = 1:size(WildType,1)
        to_plot = WildType(i,:);
        Adjust_firstvals = nanmean(to_plot(1:5));
        onehundreth_value = to_plot >= Adjust_firstvals;
        other = find(to_plot < Adjust_firstvals);
        to_plot(onehundreth_value) = 100;
        for g = 1:length(other)
            to_plot(other(g)) = (to_plot(other(g))*100)/Adjust_firstvals;
        end
        plot(Time_seconds,to_plot);
        hold on
    end
    
    % Heterozigous
    for i = 1:size(Heterozigous,1)
        to_plot = Heterozigous(i,:);
        Adjust_firstvals = nanmean(to_plot(1:5));
        onehundreth_value = to_plot >= Adjust_firstvals;
        other = find(to_plot < Adjust_firstvals);
        to_plot(onehundreth_value) = 100;
        for g = 1:length(other)
            to_plot(other(g)) = (to_plot(other(g))*100)/Adjust_firstvals;
        end
        plot(Time_seconds,to_plot);
        hold on
    end
    
    % Mutant
    for i = 1:size(Mutant,1)
        to_plot = Mutant(i,:);
        Adjust_firstvals = nanmean(to_plot(1:5));
        onehundreth_value = to_plot >= Adjust_firstvals;
        other = find(to_plot < Adjust_firstvals);
        to_plot(onehundreth_value) = 100;
        for g = 1:length(other)
            to_plot(other(g)) = (to_plot(other(g))*100)/Adjust_firstvals;
        end
        plot(Time_seconds,to_plot);
        hold on
    end
    
    plot(Time_seconds,sgolayfilt(WildType_rotifs_percent,order,framelen),'LineWidth',2,'Color',Wt_color);
    plot(Time_seconds,sgolayfilt(Heterozigous_rotifs_percent,order,framelen),'LineWidth',2,'Color',Het_color);
    plot(Time_seconds,sgolayfilt(Mutant_rotifs_percent,order,framelen),'LineWidth',2,'Color',Mut_color);
    plot(Time_seconds,sgf,'LineWidth',2,'Color','k');
    
    ylim([40 120]);
    xlabel('Time(s)')
    ylabel('% of rotifers')
    title('Average number of Rotifer eaten over time')
end

if plot_flag(5)
    % Plot WildType
    figure;
    for i = 1:size(WildType,1)
        to_plot = WildType(i,:);
        Adjust_firstvals = nanmean(to_plot(1:5));
        onehundreth_value = to_plot >= Adjust_firstvals;
        other = find(to_plot < Adjust_firstvals);
        to_plot(onehundreth_value) = 100;
        for g = 1:length(other)
            to_plot(other(g)) = (to_plot(other(g))*100)/Adjust_firstvals;
        end
        plot(Time_seconds,to_plot);
        hold on
    end
    plot(Time_seconds,sgolayfilt(WildType_rotifs_percent,order,framelen),'LineWidth',2,'Color','k');
    ylim([0 120]);
    xlabel('Time(s)')
    ylabel('% of rotifers')
    title('Average number of Rotifer eaten over time by WildType')
    
    % Plot Heterozigous
    figure;
    for i = 1:size(Heterozigous,1)
        to_plot = Heterozigous(i,:);
        Adjust_firstvals = nanmean(to_plot(1:5));
        onehundreth_value = to_plot >= Adjust_firstvals;
        other = find(to_plot < Adjust_firstvals);
        to_plot(onehundreth_value) = 100;
        for g = 1:length(other)
            to_plot(other(g)) = (to_plot(other(g))*100)/Adjust_firstvals;
        end
        plot(Time_seconds,to_plot);
        hold on
    end
    plot(Time_seconds,sgolayfilt(Heterozigous_rotifs_percent,order,framelen),'LineWidth',2,'Color','k');
    ylim([0 120]);
    xlabel('Time(s)')
    ylabel('% of rotifers')
    title('Average number of Rotifer eaten over time by Heterozigous')
    
    % Plot Mutant
    figure;
    for i = 1:size(Mutant,1)
        to_plot = Mutant(i,:);
        Adjust_firstvals = nanmean(to_plot(1:5));
        onehundreth_value = to_plot >= Adjust_firstvals;
        other = find(to_plot < Adjust_firstvals);
        to_plot(onehundreth_value) = 100;
        for g = 1:length(other)
            to_plot(other(g)) = (to_plot(other(g))*100)/Adjust_firstvals;
        end
        plot(Time_seconds,to_plot);
        hold on
    end
    plot(Time_seconds,sgolayfilt(Mutant_rotifs_percent,order,framelen),'LineWidth',2,'Color','k');
    ylim([0 120]);
    xlabel('Time(s)')
    ylabel('% of rotifers')
    title('Average number of Rotifer eaten over time by Mutant')
end

if plot_flag(6)
    % Get time
    HalfTime = find(Time_seconds > 888 & Time_seconds < 912);
    
    % Get Rotifers eaten at 15min per genotype
    Pool_Wt_Het = vertcat(WildType,Heterozigous);
    Pool_Wt_Het_15min = Pool_Wt_Het(:,HalfTime);
    Pool_Wt_Het_15min_AVG = mean(Pool_Wt_Het_15min,2);
    Pool_Wt_Het_15min_AVG = mean(Pool_Wt_Het_15min_AVG);
    
    Wt = WildType(:,HalfTime);
    Wt_15min_AVG = mean(Wt,2);
    Wt_15min_AVG = mean(Wt_15min_AVG);
    
    Het = Heterozigous(:,HalfTime);
    Het_15min_AVG = mean(Het,2);
    Het_15min_AVG = mean(Het_15min_AVG);
    
    Mut = Mutant(:,HalfTime);
    Mut_15min_AVG = mean(Mut,2);
    Mut_15min_AVG = mean(Mut_15min_AVG);
    
%     bar_to_plot = [Pool_Wt_Het_15min_AVG Mut_15min_AVG];
%     bar_name = categorical({'Wt + Hets','Mutants'});
%     bar_name = reordercats(bar_name,{'Wt + Hets','Mutants'});
%     bar_to_plot = [100-(Wt_15min_AVG*100)/50 100-(Het_15min_AVG*100)/50 100-(Mut_15min_AVG*100)/50];
    bar_to_plot = [50-Wt_15min_AVG 50-Het_15min_AVG 50-Mut_15min_AVG];
    bar_name = categorical({'Wt','Hets','Mutants'});
    bar_name = reordercats(bar_name,{'Wt','Hets','Mutants'});
    
    % Get STD and SEM for error bars
    STD_Pool = std(Pool_Wt_Het_15min);
    STD_Wt = std(Wt);
    STD_Hets = std(Het);
    STD_Mut = std(Mut);
    STD_error = [mean(STD_Pool) mean(STD_Mut)];
%     STD_error = [mean(STD_Wt) mean(STD_Hets) mean(STD_Mut)];
    SEM_Pool = std(Pool_Wt_Het_15min)/sqrt(size(Pool_Wt_Het_15min,1));
    SEM_Mut = std(Mut)/sqrt(size(Mut,1));
    SEM_Wt = std(Wt)/sqrt(size(Wt,1));
    SEM_Het = std(Het)/sqrt(size(Het,1));
%     SEM_error = [mean(SEM_Pool) mean(SEM_Mut)];
    SEM_error = [mean(SEM_Wt) mean(SEM_Het) mean(SEM_Mut)];
    
    % Plot
    figure;
    bar(bar_name,bar_to_plot);
    hold on
%     er = errorbar(bar_name,bar_to_plot,STD_error,STD_error);
    er = errorbar(bar_name,bar_to_plot,SEM_error,SEM_error);
    er.Color = [0 0 0];
    er.LineStyle = 'none';
    ylim([0 55]);
    yticks([0 10 20 30 40 50 ])
%     ylabel('Remaining rotifers after 15min')
    ylabel('Rotifers eaten after 15min')
    box off
    hold off
end

%% Count number of fish per genotype
if counting_flag
    Nfish_WT = size(find(SubTable_Sucla.Genotype == 0),1);
    message = 'There are %d Wildtype fish';
    A1 = Nfish_WT;
    str = sprintf(message,A1);
    disp(str);
    
    Nfish_HET = size(find(SubTable_Sucla.Genotype == 1),1);
    message = 'There are %d Heterozygous fish';
    A1 = Nfish_HET;
    str = sprintf(message,A1);
    disp(str);
    
    Nfish_MUT = size(find(SubTable_Sucla.Genotype == 2),1);
    message = 'There are %d Mutant fish';
    A1 = Nfish_MUT;
    str = sprintf(message,A1);
    disp(str);
end

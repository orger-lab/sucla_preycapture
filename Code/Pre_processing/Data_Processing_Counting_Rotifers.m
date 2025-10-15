%%%%%% This is a code to call a function and analize simple prey capture
%%%%%% experiments, count rotifers throughout the experiment.
%%%%%% Writen by Pedro Tomás

clear

%% Set data location and flags
Master_folder = 'D:\Prey_Capture\'; %'C:\Users\orger\Desktop\Prey_Capture\'
Experiment = 'Sucla';%'PreyCaptureGDvsZF2';
Data_folder = 'Data';
Processed_data_folder = 'Processed_Data';
Master_list = dir(fullfile(Master_folder,Experiment,Data_folder));
Main_path = fullfile(Master_folder,Experiment);
Data_path = fullfile(Master_folder,Experiment,Data_folder);
Files = setdiff({Master_list([Master_list.isdir]).name},{'.','..'}); % List of subfolders of PreyCaptureGDvsZF
Files = Files';
% save_flag(1) -> save individual data in a folder inside of each experiment folder
% save_flag(2) -> save a table with all analysed data
% save_flag(3) -> save the updated table with all analysed data
save_flag = [true true false];
% plot_flag(1) -> plot the rotifers count throughout experiment
% plot_flag(2) -> plot the average number of rotifers in time bins
plot_flag = [false false];

%% Check if Processed_Data folder and data table exists; if it does, load it and process new fish; if not, make one and process all fish
if ~exist(fullfile(Main_path,Processed_data_folder), 'dir')
    mkdir(fullfile(Main_path,Processed_data_folder))
    save_flag(3) = false;
end
Processed_data_list = dir(fullfile(Main_path,Processed_data_folder));
Processed_data_list = setdiff({Processed_data_list.name},{'.','..'});
if isempty(Processed_data_list) % if there is no data table
    disp('No processed data in the designated folder');
    
    % Build table to store data
    varTypes = ["datetime","string","string","double","cell","cell","cell","double","double","cell"];
    varNames = ["Date";"Fish_FileName";"Species";"Age_dpf";"Rotifers_Count";"Particle_Count_perPixelsize_allImages";"Area_allParticles_pixels";...
        "Rotifers_Maxsize_pixels";"Rotifers_Minsize_pixels";"Images_Frame_Number"];
    sz = [length(Files) size(varTypes,2)];
    Table = table('Size',sz,'VariableTypes',varTypes,'VariableNames',varNames);
    
    % Process the fish
    for fish=1:length(Files) % Go through each fish
        disp(Files{fish})
        % Get date and age of fish
        String = strsplit(Files{fish},'_');
        Date = datetime(String(1),'InputFormat','yyyyMMdd'); % get date of experiment
        Age = str2double(String(3));
        
        % Call Counting_Rotifers function
        [Images_FrameNumber,Rotifer_count,Full_Count,All_particles_area,Maxsize,...
            Minsize,Miscountings,Species] = Rotifers_Counter(Data_path,fish,Files,save_flag,plot_flag);
        drawnow;
        
        % Save data in the new table
        Table(fish,:) = {Date,Files{fish},Species,Age,{Rotifer_count},{Full_Count},{All_particles_area},...
            Maxsize,Minsize,{Images_FrameNumber}};
    end
    
else % if there is already a data table
    disp('A data table already exists and will be loaded!');
    
    % Load data table
    load(fullfile(Main_path,Processed_data_folder,Processed_data_list{1}))
    if exist('Table', 'var')
        PreyCapture_dataTable = Table;
        clear Table
    end
    
    % Check if the files to process already exist in the table or not
    Find_in_Table = ismember(Files,PreyCapture_dataTable.Fish_FileName); % If a file is a member, the output is 1
    
    % Remove from the file list to process the existing ones
    Files(Find_in_Table==1)=[];
    
    % If there are new files, make a table to store them
    varTypes = ["datetime","string","string","double","cell","cell","cell","double","double","cell"];
    varNames = ["Date";"Fish_FileName";"Species";"Age_dpf";"Rotifers_Count";"Particle_Count_perPixelsize_allImages";"Area_allParticles_pixels";...
        "Rotifers_Maxsize_pixels";"Rotifers_Minsize_pixels";"Images_Frame_Number"];
    sz = [size(Files,1) size(varTypes,2)];
    Table = table('Size',sz,'VariableTypes',varTypes,'VariableNames',varNames);
    
    % Process the new fish
    for fish=1:length(Files) % Go through each fish
        disp(Files{fish})
        % Get date and age of fish
        String = strsplit(Files{fish},'_');
        Date = datetime(String(1),'InputFormat','yyyyMMdd'); % get date of experiment
        Age = str2double(String(3));
        
        % Call Rotifers_Counter function
        %%% Go to the function and make sure the Camera_FrameRate is
        %%% correct and matching what was used in the experimental setup!!!
        [Images_FrameNumber,Rotifer_count,Full_Count,All_particles_area,Maxsize,...
            Minsize,Miscountings,Species] = Rotifers_Counter(Data_path,fish,Files,save_flag,plot_flag);
        drawnow;
        
        % Save the current fish values in a table
        Table(fish,:) = {Date,Files{fish},Species,Age,{Rotifer_count},{Full_Count},{All_particles_area},...
            Maxsize,Minsize,{Images_FrameNumber}};
    end
    % Append the new table to the existing one
    PreyCapture_dataTable = vertcat(PreyCapture_dataTable,Table); % Append the new table to the end of the old one
    
    % Save the updated table!
    if save_flag(3)
        save(fullfile(Main_path,Processed_data_folder,'PreyCapture_dataTable.mat'),'PreyCapture_dataTable');
        message = 'Data Table updated and saved!';
        disp(message)
    end
end

if save_flag(2)
    save(fullfile(Main_path,Processed_data_folder,'PreyCapture_dataTable.mat'),'Table');
    message = 'Data Table saved!';
    disp(message)
end

if ~save_flag(2) && ~save_flag(3)
    message = 'NO Data Table saved or updated!!! NOTHING SAVED!!!';
    disp(message)
end
disp('Done!')


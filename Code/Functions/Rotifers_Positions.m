function [Images_FrameNumber,Rotifer_count,Full_Count,All_particles_area,Maxsize,Minsize,Miscountings,Species] = Rotifers_Positions(Data_path,fish,Files,save_flag,plot_flag)
%UNTITLED15 Summary of this function goes here
%   Detailed explanation goes here: this function takes as input the folder
%   with all the images and counts the rotifers in the arena; it plots 4
%   simples graphs per fish, two histograms of particle sizes in the arena,
%   the full count of rotifers throught time and average count in time bins

%%%%%% This is a code to analize simple prey capture experiments and count
%%%%%% rotifers throughout the experiment. Originally writen by MiChael Orger and
%%%%%% adapted by Pedro Tomás

%% Set independent variables
Recalcthreshold = 10000; % Threshould to recalculate the background
Image_threshold = 0.03; % Minimum pixel intensity threshold (in a scale that goes from 0-1) for detection of a particle
Maxsize = 75; % Maximum pixel size allowed for a rotifer
Unit_RGB_normalization = 255; % To normalize pixel intensity values from 0 to 1
Frame_number_start = 2; % Where the beginning of the frame number is found in the file name; default 8 
Frame_number_end = 10; % Where the end of the frame number is found in the file name; default 16
Background_frames = 40; % Number of background frames
Time_bin = 10; % Bin size, in seconds, to use to make bins and average rotifer counts over that time period
Max_rotifer_number = 60; % Maximum number of rotifers that can be in the arena; default 110
Camera_FrameRate = 700; % Aquasition frame rate of the camera

%% Start analysis here
% Get species
String = strsplit(Files{fish},'_');
Species = String{2};

% Get all the images
All_images = dir(fullfile(Data_path,Files{fish},'*.png'));

% Get frame number of images
if size(String{2},2) > 5 % check if it is a rotifers file
    Frame_number_start = 8; % Where the beginning of the frame number is found in the file name; default 8
    Frame_number_end = 16; % Where the end of the frame number is found in the file name; default 16
elseif size(All_images(1).name,2) < 23 % check if images were saved using regular tracker
    Frame_number_start = 2; % Where the beginning of the frame number is found in the file name; default 8
    Frame_number_end = 10; % Where the end of the frame number is found in the file name; default 16
elseif size(All_images(1).name,2) > 23 % check if images were saved using alex tracker
    Frame_number_start = 8; % Where the beginning of the frame number is found in the file name; default 8
    Frame_number_end = 16; % Where the end of the frame number is found in the file name; default 16
end
Images_FrameNumber = zeros(size(All_images,1),1);
for n = 1:length(All_images)
    Images_FrameNumber(n) = str2double(All_images(n).name(Frame_number_start:Frame_number_end));
end

%% Choose images to analyse
if Species == "Rotifers"
    Images2use = 1; % Images to use (for the analysis) starts at 4 to skip first 3 frames of experiment
    for i = 3:2:size(Images_FrameNumber,1)
        Next_image = i;
        if ~isempty(Next_image)
            Images2use = [Images2use Next_image]; % Concatenate images to use
        else
            break
        end
    end
else
    Images2use = 4; % Images to use (for the analysis) starts at 4 to skip first 3 frames of experiment
    for i = 5:size(Images_FrameNumber,1)
        Next_image = i;
        if ~isempty(Next_image)
            Images2use = [Images2use Next_image]; % Concatenate images to use
        else
            break
        end
    end
end
All_images = All_images(Images2use'); % Get rid of images that will not be used
Images_number = length(All_images);
clear Images_FrameNumber

%% Make background
Image1 = imread(fullfile(Data_path,Files{fish},All_images(1).name));% Get the first image
Image_size = size(Image1);
Background_images = zeros([Image_size Background_frames]);
for f = 1:Background_frames % Iterate through the number of frames desired in the background
    Background_images(:,:,f)=imread(fullfile(Data_path,Files{fish},All_images(f).name)); % Make a matrix with all background images stacked
end
Background = median(Background_images,3)/Unit_RGB_normalization; % Calculate median background
%     figure;imshow(Background); title('Background image');
Full_Count = zeros(1,1001); % Variable to store all particles found in the images

%% Build histogram to find minimum pixel size value for rotifers
for i = 1:100 % Iterate through 100 images to be able to generate a clean histogram, from where the minimum value will be selected
    Current_image = double(imread(fullfile(Data_path,Files{fish},All_images(i).name)))/Unit_RGB_normalization; % Get this image
    Subtracted_image = (Background - Current_image); % Subtract background
    CC = bwconncomp(Subtracted_image > Image_threshold); % Get all particles above the image threshold
    s = regionprops(CC,'Area'); % Calculate particles area
    Sizes = [s.Area]; % Get particles area
    All_particles_area(i) = sum(Sizes); % Sum all the areas
    if (All_particles_area(i) > Recalcthreshold) % In case there are illumination issues and more/bigger things are detected in the image
        if (i+Background_frames <= length(All_images))% Redo background
            for m = 1:Background_frames
                Background_images(:,:,m)=imread(fullfile(Data_path,Files{fish},All_images(i+m).name));
            end
            Background = median(Background_images,3)/Unit_RGB_normalization;
            Subtracted_image = (Background-Current_image);
            CC = bwconncomp(Subtracted_image > Image_threshold);
            s = regionprops(CC,'Area');
            Sizes = [s.Area];
            All_particles_area(i) = sum(Sizes);
        end
    end
    Counts = hist(Sizes,0:1000);
    Full_Count = Counts + Full_Count;
    Background_images(:,:,mod(i,Background_frames)+1) = Current_image*Unit_RGB_normalization; % Add images to the background in a circular way
    Background = median(Background_images,3)/Unit_RGB_normalization; % Update the background after each image
end
% figure; plot(Full_Count); xlim([0 100]); % Check the full count to see where to find the minimum value for a rotifer
% xlabel('Pixel size')
% ylabel('Number of particles')
% title('Histogram of particles pixel size')

% Calculate minimum pixel size for the rotifers
% index = max(Full_Count(10:30));
index = max(Full_Count(10:Maxsize)); % Find maximum value; use that value to set an upper limit to the values from where the minimum rotifer size will be found
Full_Count = Full_Count(2:find(Full_Count == index)+5); % Restricting sizes of particles from where the minimum value for rotifers size will be selected
Full_Count = medfilt1(Full_Count,5); % Apply 5th order median filter to the counts
% figure; plot(Full_Count); xlim([0 length(Full_Count)]); xlabel('Pixel size'); ylabel('Number of particles');
[~,index] = min(Full_Count); % Get the index of the minimum value in Full_Count
Minsize = index;
if Minsize < 5
    Minsize = 5;
end
disp(strcat('Minimum size=', num2str(Minsize)))

%% Recalculate background to have it fully clean
Background_images = zeros([Image_size Background_frames]);
for n=1:Background_frames
    Background_images(:,:,n) = imread(fullfile(Data_path,Files{fish},All_images(n).name));
end
Background = median(Background_images,3)/Unit_RGB_normalization;
Full_Count = zeros(1,1001); % Reset full count

%% Detect rotifers in every image
Counter = 1;
for r = 1:Images_number % Iterate through all images
    if mod(r,100) == 0
        disp(r)
    end
    Current_image = double(imread(fullfile(Data_path,Files{fish},All_images(r).name)))/Unit_RGB_normalization; % Get this image
    Subtracted_image = (Background - Current_image); % Subtract background
%     figure;imshow(Subtracted_image > Image_threshold);
    CC = bwconncomp(Subtracted_image > Image_threshold); % Get all particles above the image threshold
    s = regionprops(CC,'Area'); % Calculate particles area
    centroids = regionprops(CC,'Centroid'); % Calculate particles centroidd
    Sizes = [s.Area]; % Get particles area
    All_particles_area(r) = sum(Sizes); % Sum all the areas
    
    if (All_particles_area(r) > Recalcthreshold) % In case there are illumination issues and more/bigger things are detected in the image
        if (r+Background_frames <= length(All_images)) % Redo background
            for m = 1:Background_frames
                Background_images(:,:,m) = imread(fullfile(Data_path,Files{fish},All_images(r+m).name));
            end
            Background = median(Background_images,3)/Unit_RGB_normalization;
            Subtracted_image = (Background - Current_image);
            CC = bwconncomp(Subtracted_image > Image_threshold);
            s = regionprops(CC,'Area');
    centroids = regionprops(CC,'Centroid'); % Calculate particles centroidd
            Sizes = [s.Area];
            All_particles_area(r) = sum(Sizes); % Variable to be saved for posterior troubleshooting of data
        end
    end
    
    allcentroids=reshape([centroids.Centroid],2,length(centroids));
    centroidlist{r}.centroids=allcentroids;
    
    Counts = hist(Sizes,0:1000);
    Full_Count = Counts + Full_Count; % Update particle counts for each pixel size
    
    % Clear particles that are too big or too small to be rotifers
    Sizes(Sizes > Maxsize) = [];
    Sizes(Sizes < Minsize) = [];
    Rotifer_count(r) = length(Sizes); % Counts rotifers
    if Rotifer_count(r) > Max_rotifer_number
        Miscountings(1,Counter) = r; % Save which image gave error
        Miscountings(2,Counter) = str2double(All_images(r).name(Frame_number_start:Frame_number_end)); % Get image frame number
        Miscountings(3,Counter) = Rotifer_count(r); % Get the wrong counting of rotifers
        Counter = Counter + 1;
    end
    
    % Update background
    Background_images(:,:,mod(r,Background_frames)+1) = Current_image*Unit_RGB_normalization; % Add images to the background in a circular way
    Background = median(Background_images,3)/Unit_RGB_normalization;
    Images_FrameNumber(r) = str2double(All_images(r).name(Frame_number_start:Frame_number_end));
end
% if exist('Miscountings')
%     Miscountings = Miscountings';
%     Miscountings = array2table(Miscountings,'VariableNames',{'r iterator','Frame number','Particles count'});
% end

Time_seconds = (Images_FrameNumber(1:length(Rotifer_count)) - Images_FrameNumber(1))/Camera_FrameRate; % Calculate time in seconds
for n = 0:round(Time_seconds(end)/Time_bin) % Iterate through time according to the time bin size
    Times(n+1) = n*Time_bin; % Make bins
    if Times(n+1) > Time_seconds(end)
        Difference = Time_seconds(end)-Times(n);
        Times(n+1) = Time_seconds(end);
        Average_Rotifers_Count(n+1) = mean(Rotifer_count((Time_seconds > n*Difference) & (Time_seconds <= (n+1)*Difference))); % Average rotifercount that are within each time bin
    else
        Average_Rotifers_Count(n+1) = mean(Rotifer_count((Time_seconds > n*Time_bin) & (Time_seconds <= (n+1)*Time_bin))); % Average rotifercount that are within each time bin
    end
end

%% Save data
if save_flag(1)
    Save_folder = fullfile(Data_path,Files{fish},'Analyzed_Data');
    mkdir(Save_folder)
    if exist('Miscountings')
        save(fullfile(Save_folder,'posdata.mat'),'Times','Average_Rotifers_Count','Images_FrameNumber',...
            'Rotifer_count','Full_Count','All_particles_area','Maxsize','Minsize','Miscountings','centroidlist')
    else
        Miscountings = 0;
        save(fullfile(Save_folder,'posdata.mat'),'Times','Average_Rotifers_Count','Images_FrameNumber',...
            'Rotifer_count','Full_Count','All_particles_area','Maxsize','Minsize','Miscountings','centroidlist')
    end
else
    if ~exist('Miscountings')
        Miscountings = 0;
    end
end

if plot_flag(1)
    figure;
    plot(Time_seconds,Rotifer_count);
    ylim([0 Max_rotifer_number+20]);
    xlabel('Time(s)')
    ylabel('Number of rotifers')
    title(strcat('Rotifers count throughout experiment',{' '},Files{fish}),'Interpreter','none')
end

if plot_flag(2)
    figure;
    plot(Times,Average_Rotifers_Count);
    ylim([0 Max_rotifer_number+10]);
    xlabel(strcat('Time(',num2str(Time_bin),'s bins)'))
    ylabel('Average number of rotifers')
    title(strcat('Average number of Rotifer per 10s bins',{' '},Files{fish}),'Interpreter','none')
end
end

clc;
clear;
close all;

%% Step 1 - Read Image

img = imread('disease_leaf4.jpeg');

figure;
imshow(img);
title('Original Leaf Image');

%% Step 2 - Resize

img = imresize(img,[512 512]);

figure;
imshow(img);
title('Resized Image');

%% Step 3 - Median Filtering

filteredImg = medfilt3(img);

figure;
imshow(filteredImg);
title('Median Filtered Image');

%% Step 4 - Histogram Equalization

labImg = rgb2lab(filteredImg);

L = labImg(:,:,1);

L = adapthisteq(uint8(L),...
    'ClipLimit',0.003);

labImg(:,:,1) = double(L);

enhancedImg = lab2rgb(labImg);

figure;
imshow(enhancedImg);
title('Enhanced Image');

%% Step 5 - RGB to LAB

labImg = rgb2lab(enhancedImg);

a = labImg(:,:,2);
b = labImg(:,:,3);

%% Step 6 - Disease Detection

% Brown/yellow diseased regions usually have
% higher a-channel values

diseaseMask = a > 10;

figure;
imshow(diseaseMask);
title('Initial Disease Detection');

%% Step 7 - Morphological Processing

diseaseMask = imopen(diseaseMask,...
    strel('disk',3));

diseaseMask = imclose(diseaseMask,...
    strel('disk',5));

diseaseMask = bwareaopen(diseaseMask,50);

diseaseMask = imfill(diseaseMask,'holes');

figure;
imshow(diseaseMask);
title('Disease Regions');

%% Step 8 - Edge Detection

edges = edge(diseaseMask,'Canny');

figure;
imshow(edges);
title('Disease Boundaries');

%% Step 9 - Severity Calculation

totalPixels = numel(diseaseMask);

diseasePixels = sum(diseaseMask(:));

severity = ...
    (diseasePixels/totalPixels)*100;

fprintf('\n');
fprintf('Image Pixels = %d\n',...
    totalPixels);

fprintf('Disease Pixels = %d\n',...
    diseasePixels);

fprintf('Disease Severity = %.2f %%\n',...
    severity);

%% Step 10 - Overlay Disease Regions

overlay = img;

red = overlay(:,:,1);

red(diseaseMask) = 255;

overlay(:,:,1) = red;

figure;
imshow(overlay);
title(['Disease Severity = ',...
    num2str(severity,'%.2f'),...
    '%']);

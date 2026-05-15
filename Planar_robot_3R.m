
Planar_robot_3R.m

Page
1
/ %[output:2701e501]
1
100%
% Making a 3 DOF planar robot with Three revolute joints
clc; clear; close all;

figure(1);
hold on; grid on;
axis([-2 5 -1 5]);
axis equal;

%Plotting the ground
plot([-2,5],[0,0],'k-');

theta1 = 0; %in degrees
theta2 = 0;
theta3 = 0;

link1 = 3; %length of link 1
link2 = 2; %length of link 2

%Making first link
x1 = link1*cosd(theta1);
y1 = link1*sind(theta1);
plot(0,0,'bo', MarkerSize=10);
plot([0 x1],[0 y1],'b-',LineWidth = 3);

%Making second link
x2 = x1 + link2*cosd(theta1+theta2);
y2 = y1 + link2*sind(theta1+theta2);
plot(x1,y1,'go', MarkerSize=10);
plot([x1 x2],[y1 y2],'g-',LineWidth = 3);

% Making End-effector (gripper)
x3 = x2 + 0.001*cosd(theta1+theta2+theta3);
y3 = y2 + 0.001*sind(theta1+theta2+theta3);
plot(x3,y3,'r.',MarkerSize=20);

m1 = (y3-y2)/(x3-x2);
m2 = -1/m1;
c = y2-(m2*x2);
syms x y
% Y = m2*x + c;
% (x-h)^2 + (y-k)^2 = R^2
func1 = y - m2*x -c;
func2 = (x-x2)^2 + (y-y3)^2 - 0.3^2;
pt = solve([func1;func2],[x,y]);
if(size(pt,2) == 1)
    plot([x2,x2],[y2-0.3,y2+0.3],'r-',LineWidth = 3);
    plot([x2,x2+0.1],[y2+0.3,y2+0.3],'r-',LineWidth = 3);
    plot([x2,x2+0.1],[y2-0.3,y2-0.3],'r-',LineWidth = 3);
else 
    plot([pt.x(1),pt.x(2)],[pt.y(1),pt.y(2)],'r-',LineWidth = 3);
    plot([pt.x(1),pt.x(1)+300*(x3-x2)],[pt.y(1),pt.y(1)+300*(y3-y2)],'r-',LineWidth = 3);
    plot([pt.x(2),pt.x(2)+300*(x3-x2)],[pt.y(2),pt.y(2)+300*(y3-y2)],'r-',LineWidth = 3);
end

Displaying Planar_robot_3R.m.

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright"}
%---
%[output:2701e501]
%   data: {"dataType":"error","outputData":{"errorType":"syntax","isTransient":false,"text":"Invalid use of operator."}}
%---

classdef app1 < matlab.apps.AppBase

    %=========================================================
    % UI COMPONENTS
    %=========================================================
    properties (Access = public)

        UIFigure matlab.ui.Figure
        UIAxes matlab.ui.control.UIAxes

        Theta1Knob matlab.ui.control.Knob
        Theta2Knob matlab.ui.control.Knob
        Theta3Knob matlab.ui.control.Knob

    end

    %=========================================================
    % ROBOT / OBJECT VARIABLES
    %=========================================================
    properties (Access = private)

        % Object state
        objectPicked = false;

        % Claw state
        clawClosed = false;

        % Object position
        objX = 2.8;
        objY = 0;

        % Destination box position
        placeX = 4.5;
        placeY = 1.5;

    end

    %=========================================================
    % DRAW ROBOT
    %=========================================================
    methods (Access = private)

        function drawRobot(app)

            % Clear axes
            cla(app.UIAxes);

            hold(app.UIAxes,'on');
            grid(app.UIAxes,'on');

            axis(app.UIAxes,[-2 10 -2 7]);
            axis(app.UIAxes,'equal');

            title(app.UIAxes,'Automatic Pick and Place Robot');

            % Ground line
            plot(app.UIAxes,[-2 10],[0 0],'k--');

            %=================================================
            % ROBOT PARAMETERS
            %=================================================

            L1 = 3;
            L2 = 2;
            L3 = 1;

            theta1 = deg2rad(app.Theta1Knob.Value);
            theta2 = deg2rad(app.Theta2Knob.Value);
            theta3 = deg2rad(app.Theta3Knob.Value);

            %=================================================
            % FORWARD KINEMATICS
            %=================================================

            % Base
            O = [0 0];

            % Joint 1
            A = [
                L1*cos(theta1)
                L1*sin(theta1)
            ];

            % Joint 2
            B = [
                A(1) + L2*cos(theta1+theta2)
                A(2) + L2*sin(theta1+theta2)
            ];

            % End effector
            C = [
                B(1) + L3*cos(theta1+theta2+theta3)
                B(2) + L3*sin(theta1+theta2+theta3)
            ];

            %=================================================
            % DRAW ROBOT LINKS
            %=================================================

            % Link 1
            plot(app.UIAxes,...
                [O(1) A(1)],...
                [O(2) A(2)],...
                'b-','LineWidth',5);

            % Link 2
            plot(app.UIAxes,...
                [A(1) B(1)],...
                [A(2) B(2)],...
                'g-','LineWidth',5);

            % Link 3
            plot(app.UIAxes,...
                [B(1) C(1)],...
                [B(2) C(2)],...
                'r-','LineWidth',5);

            %=================================================
            % DRAW JOINTS
            %=================================================

            plot(app.UIAxes,O(1),O(2),...
                'bo','MarkerSize',12,'MarkerFaceColor','b');

            plot(app.UIAxes,A(1),A(2),...
                'go','MarkerSize',12,'MarkerFaceColor','g');

            plot(app.UIAxes,B(1),B(2),...
                'mo','MarkerSize',12,'MarkerFaceColor','m');

            %=================================================
            % AUTOMATIC PICK DETECTION
            %=================================================

            distance = sqrt(...
                (C(1)-app.objX)^2 + ...
                (C(2)-app.objY)^2);

            % If claw touches object
            if distance < 0.4 && app.objectPicked == false

                app.objectPicked = true;

                app.clawClosed = true;

            end

            %=================================================
            % OBJECT FOLLOWS CLAW
            %=================================================

            if app.objectPicked == true

                app.objX = C(1);
                app.objY = C(2);

            end

            %=================================================
            % AUTOMATIC PLACE DETECTION
            %=================================================

            placeDistance = sqrt(...
                (C(1)-app.placeX)^2 + ...
                (C(2)-app.placeY)^2);

            % Release object in destination
            if placeDistance < 0.5 && app.objectPicked == true

                app.objectPicked = false;

                app.clawClosed = false;

                app.objX = app.placeX;
                app.objY = app.placeY;

            end

            %=================================================
            % DRAW CLAW
            %=================================================

            gripLength = 0.3;

            angle = theta1 + theta2 + theta3;

            % Claw open / close
            if app.clawClosed == true

                gripGap = 0.05;

            else

                gripGap = 0.3;

            end

            gx1 = C(1) + gripGap*cos(angle + pi/2);
            gy1 = C(2) + gripGap*sin(angle + pi/2);

            gx2 = C(1) + gripGap*cos(angle - pi/2);
            gy2 = C(2) + gripGap*sin(angle - pi/2);

            % Main claw
            plot(app.UIAxes,...
                [gx1 gx2],...
                [gy1 gy2],...
                'r-','LineWidth',4);

            % Finger 1
            plot(app.UIAxes,...
                [gx1 gx1+0.25*cos(angle)],...
                [gy1 gy1+0.25*sin(angle)],...
                'r-','LineWidth',4);

            % Finger 2
            plot(app.UIAxes,...
                [gx2 gx2+0.25*cos(angle)],...
                [gy2 gy2+0.25*sin(angle)],...
                'r-','LineWidth',4);

            %=================================================
            % DRAW OBJECT
            %=================================================

            rectangle(app.UIAxes,...
                'Position',...
                [app.objX-0.15 app.objY-0.15 0.3 0.3],...
                'FaceColor','white',...
                'EdgeColor','white',...
                'LineWidth',2);

            %=================================================
            % DRAW DESTINATION BOX
            %=================================================

            rectangle(app.UIAxes,...
                'Position',...
                [app.placeX app.placeY 1 1],...
                'EdgeColor','white',...
                'LineWidth',4);

            hold(app.UIAxes,'off');

        end

    end

    %=========================================================
    % CALLBACKS
    %=========================================================
    methods (Access = private)

        % Startup
        function startupFcn(app)

            app.Theta1Knob.Value = 45;
            app.Theta2Knob.Value = 0;
            app.Theta3Knob.Value = 0;

            drawRobot(app);

        end

        % Theta 1
        function Theta1Changed(app, event)

            drawRobot(app);

        end

        % Theta 2
        function Theta2Changed(app, event)

            drawRobot(app);

        end

        % Theta 3
        function Theta3Changed(app, event)

            drawRobot(app);

        end

    end

    %=========================================================
    % CREATE UI COMPONENTS
    %=========================================================
    methods (Access = private)

        function createComponents(app)

            % Main window
            app.UIFigure = uifigure;

            app.UIFigure.Position = [100 100 1200 700];

            app.UIFigure.Name = 'Automatic Pick and Place Robot';

            %=================================================
            % AXES
            %=================================================

            app.UIAxes = uiaxes(app.UIFigure);

            app.UIAxes.Position = [50 180 1050 470];

            %=================================================
            % THETA 1 KNOB
            %=================================================

            app.Theta1Knob = uiknob(app.UIFigure,'continuous');

            app.Theta1Knob.Position = [120 50 70 70];

            app.Theta1Knob.Limits = [0 360];

            app.Theta1Knob.ValueChangedFcn = ...
                createCallbackFcn(app,@Theta1Changed,true);

            %=================================================
            % THETA 2 KNOB
            %=================================================

            app.Theta2Knob = uiknob(app.UIFigure,'continuous');

            app.Theta2Knob.Position = [420 50 70 70];

            app.Theta2Knob.Limits = [0 360];

            app.Theta2Knob.ValueChangedFcn = ...
                createCallbackFcn(app,@Theta2Changed,true);

            %=================================================
            % THETA 3 KNOB
            %=================================================

            app.Theta3Knob = uiknob(app.UIFigure,'continuous');

            app.Theta3Knob.Position = [720 50 70 70];

            app.Theta3Knob.Limits = [0 360];

            app.Theta3Knob.ValueChangedFcn = ...
                createCallbackFcn(app,@Theta3Changed,true);

        end

    end

    %=========================================================
    % MAIN APP
    %=========================================================
    methods (Access = public)

        function app = app1

            createComponents(app)

            startupFcn(app)

        end

    end

end
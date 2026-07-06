classdef quitbutton2 < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure  matlab.ui.Figure
        Button    matlab.ui.control.Button  %save
        Button_2  matlab.ui.control.Button  %quit
        Button_3  matlab.ui.control.Button  %pause
        Button_4  matlab.ui.control.Button  %buz
        Button_5  matlab.ui.control.Button  %water 
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: Button
        function ButtonPushed(app, event)
            global quitflag 
            quitflag = 2;
        end

        % Button pushed function: Button_2
        function Button_2Pushed(app, event)
            global quitflag 
            quitflag = 1;
        end

        % Button pushed function: Button_3
        function Button_3Pushed(app, event)
            global quitflag
            if quitflag == 0
                quitflag = -1;
                app.Button_3.Text = 'Pause';
                app.Button_3.FontColor = [0.7 0 0];
            elseif quitflag == -1
                quitflag = 0;
                app.Button_3.Text = 'On air';
                app.Button_3.FontColor = [0 0 0];
            end
        end
        
        % Button pushed function: Button_5
        function Button_4Pushed(app, event)
            global buzflag      
            if buzflag == 0
                buzflag = 1;
                app.Button_4.Text = 'Buzzer on';
                app.Button_4.FontColor = [0 0.3 0];
            elseif buzflag == 1
                buzflag = 0; 
                app.Button_4.Text = 'Buzzer off';
                app.Button_4.FontColor = [0 0 0];
            end
        end        
        
        % Button pushed function: Button_5
        function Button_5Pushed(app, event)
            global dq1 rwdnum wtlen
            rwdnum = rwdnum + 1;
            write(dq1,[0,1,0,0,0,0]) 
            pause(wtlen/1000);
            write(dq1,[0,0,0,0,0,0])
            pause(0.2)
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 368 230];
            app.UIFigure.Name = 'MATLAB App';

            % Create Button
            app.Button = uibutton(app.UIFigure, 'push');
            app.Button.ButtonPushedFcn = createCallbackFcn(app, @ButtonPushed, true);
            app.Button.Position = [65 162 243 56];
            app.Button.FontSize = 15;
            app.Button.FontWeight = 'bold';
            app.Button.Text = 'Save and quit';

            % Create Button_2
            app.Button_2 = uibutton(app.UIFigure, 'push');
            app.Button_2.ButtonPushedFcn = createCallbackFcn(app, @Button_2Pushed, true);
            %app.Button_2.Position = [67 86 243 57];
            app.Button_2.Position = [192 90 116 51];
            app.Button_2.FontSize = 15;
            app.Button_2.FontWeight = 'bold';
            app.Button_2.Text = 'Quit';
            
            % Create Button_3
            app.Button_3 = uibutton(app.UIFigure, 'push');
            app.Button_3.ButtonPushedFcn = createCallbackFcn(app, @Button_3Pushed, true);
            %app.Button_3.Position = [65 21 116 51];
            app.Button_3.Position = [65 90 116 51];
            app.Button_3.FontSize = 15;
            app.Button_3.FontWeight = 'bold';
            app.Button_3.Text = 'On air';
            app.Button_3.FontColor = [0 0 0];
            
            % Create Button_4
            app.Button_4 = uibutton(app.UIFigure, 'push');
            app.Button_4.ButtonPushedFcn = createCallbackFcn(app, @Button_4Pushed, true);
            app.Button_4.Position = [65 21 116 51];
            app.Button_4.FontSize = 15;
            app.Button_4.FontWeight = 'bold';
            app.Button_4.Text = 'Buzzer off';
            app.Button_4.FontColor = [0 0 0];
            
            % Create Button_5
            app.Button_5 = uibutton(app.UIFigure, 'push');
            app.Button_5.ButtonPushedFcn = createCallbackFcn(app, @Button_5Pushed, true);
            app.Button_5.Position = [192 21 116 51];
            app.Button_5.FontSize = 15;
            app.Button_5.FontWeight = 'bold';
            app.Button_5.Text = 'Water';
            app.Button_5.FontColor = [0 0 0.7];

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = quitbutton2

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.UIFigure)

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.UIFigure)
        end
    end
end

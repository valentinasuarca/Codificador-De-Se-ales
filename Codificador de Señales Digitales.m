classdef CLASSWORK_2_Valentina < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                  matlab.ui.Figure
        GridLayout                matlab.ui.container.GridLayout
        LeftPanel                 matlab.ui.container.Panel
        BitsEditField             matlab.ui.control.EditField
        BitsEditFieldLabel        matlab.ui.control.Label
        BitAltoDropDown           matlab.ui.control.DropDown
        BitAltoDropDownLabel      matlab.ui.control.Label
        Knob                      matlab.ui.control.Knob
        DuracindeBitEditField     matlab.ui.control.NumericEditField
        NPeriodosLabel            matlab.ui.control.Label
        AmplitudVEditField        matlab.ui.control.NumericEditField
        AmplitudLabel             matlab.ui.control.Label
        GraficarButton            matlab.ui.control.Button
        TipoListBox               matlab.ui.control.ListBox
        TipoListBoxLabel          matlab.ui.control.Label
        CodificadordesealesLabel  matlab.ui.control.Label
        RightPanel                matlab.ui.container.Panel
        UIAxes2                   matlab.ui.control.UIAxes
        UIAxes                    matlab.ui.control.UIAxes
    end

    % Properties that correspond to apps with auto-reflow
    properties (Access = private)
        onePanelWidth = 576;
    end

  

    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: GraficarButton
        function GraficarButtonPushed(app, event)
      clc;

     Data = app.BitsEditField.Value;
     A = app.AmplitudVEditField.Value; % Amplitud
     tb = round(app.DuracindeBitEditField.Value);
     tipo = app.TipoListBox.Value; 

     High_bit = app.BitAltoDropDown.Value; % Obtener el valor como string ('0' o '1')


     % PROCESS
    uno = ones(1,tb);
    cero = zeros(1,tb);

    Cadena = []; % Variable para lo que voy a graficar 
    Inversacadena = [];
    for n = 1:length(Data)
        if(Data(n) == '0')
            Cadena = [Cadena cero];
            Inversacadena = [Inversacadena uno];
        else
            Cadena = [Cadena uno];
            Inversacadena = [Inversacadena cero];
        end
    end

    if strcmp(High_bit, '1')
       bitstream = 5*Cadena;
    else
       bitstream = 5*Inversacadena;
    end

    % Create time vector for plotting
    t = 0:(length(Cadena)-1);

    switch tipo
        case 'Unipolar Positiva NRZ'
            senal = A * Cadena;
        
        case 'Unipolar Negativa NRZ'
            senal = -A * Cadena;
        
        case 'Polar NRZ'
            senal = A * (2 * Cadena - 1);
        
        case 'Bipolar NRZ'
            nivel = A; % Alterna entre A y -A
            senal = zeros(size(Cadena));
            idx = 1;
            for n = 1:length(Data)
                if Data(n) == '1'
                    senal(idx:idx+tb-1) = nivel;
                    nivel = -nivel; % Alterna la polaridad
                end
                idx = idx + tb;
            end
        
        case 'MANCHESTER'
            senal = [];
            for n = 1:length(Data)
                if Data(n) == '0'
                    senal = [senal, A*ones(1, tb/2), -A*ones(1, tb/2)];
                else
                    senal = [senal, -A*ones(1, tb/2), A*ones(1, tb/2)];
                end
            end
            % Create new time vector for the Manchester coding
            t = 0:(length(senal)-1);
        
        otherwise
            return;
    end

    
   
    plot(app.UIAxes, bitstream, 'LineWidth', 2, 'Color', rand(1,3));
    xlabel(app.UIAxes, 'Tiempo');
    ylabel(app.UIAxes, 'Amplitud');
    title(app.UIAxes, ['Data (Input bits): ', Data]);
    grid(app.UIAxes, "on");


    cla(app.UIAxes2);
    plot(app.UIAxes2, t, senal, 'LineWidth', 2, 'Color', rand(1,3)); 
    title(app.UIAxes2, ['Tipo de señal: ', tipo]);
    xlabel(app.UIAxes2, 'Tiempo');
    ylabel(app.UIAxes2, 'Amplitud');
    grid(app.UIAxes2, "on");

        end

        % Value changed function: Knob
        function KnobValueChanged(app, event)
            app.AmplitudVEditField.Value = app.Knob.Value;
        end

        % Button down function: RightPanel
        function BitsEditFieldValueChanged(app, event)
           
        end

        % Changes arrangement of the app based on UIFigure width
        function updateAppLayout(app, event)
            currentFigureWidth = app.UIFigure.Position(3);
            if(currentFigureWidth <= app.onePanelWidth)
                % Change to a 2x1 grid
                app.GridLayout.RowHeight = {480, 480};
                app.GridLayout.ColumnWidth = {'1x'};
                app.RightPanel.Layout.Row = 2;
                app.RightPanel.Layout.Column = 1;
            else
                % Change to a 1x2 grid
                app.GridLayout.RowHeight = {'1x'};
                app.GridLayout.ColumnWidth = {220, '1x'};
                app.RightPanel.Layout.Row = 1;
                app.RightPanel.Layout.Column = 2;
            end
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.AutoResizeChildren = 'off';
            app.UIFigure.Position = [100 100 640 480];
            app.UIFigure.Name = 'MATLAB App';
            app.UIFigure.SizeChangedFcn = createCallbackFcn(app, @updateAppLayout, true);

            % Create GridLayout
            app.GridLayout = uigridlayout(app.UIFigure);
            app.GridLayout.ColumnWidth = {220, '1x'};
            app.GridLayout.RowHeight = {'1x'};
            app.GridLayout.ColumnSpacing = 0;
            app.GridLayout.RowSpacing = 0;
            app.GridLayout.Padding = [0 0 0 0];
            app.GridLayout.Scrollable = 'on';

            % Create LeftPanel
            app.LeftPanel = uipanel(app.GridLayout);
            app.LeftPanel.BackgroundColor = [0.8 0.8 0.8];
            app.LeftPanel.Layout.Row = 1;
            app.LeftPanel.Layout.Column = 1;

            % Create CodificadordesealesLabel
            app.CodificadordesealesLabel = uilabel(app.LeftPanel);
            app.CodificadordesealesLabel.FontSize = 18;
            app.CodificadordesealesLabel.FontWeight = 'bold';
            app.CodificadordesealesLabel.FontColor = [0.9098 0.0196 0.5686];
            app.CodificadordesealesLabel.Position = [9 435 203 23];
            app.CodificadordesealesLabel.Text = 'Codificador de señales';

            % Create TipoListBoxLabel
            app.TipoListBoxLabel = uilabel(app.LeftPanel);
            app.TipoListBoxLabel.HorizontalAlignment = 'right';
            app.TipoListBoxLabel.FontWeight = 'bold';
            app.TipoListBoxLabel.Position = [12 400 33 22];
            app.TipoListBoxLabel.Text = 'Tipo ';

            % Create TipoListBox
            app.TipoListBox = uilistbox(app.LeftPanel);
            app.TipoListBox.Items = {'Unipolar Positiva NRZ', 'Unipolar Negativa NRZ', 'Polar NRZ', 'Bipolar NRZ', 'MANCHESTER'};
            app.TipoListBox.Position = [60 332 138 92];
            app.TipoListBox.Value = 'Unipolar Positiva NRZ';

            % Create GraficarButton
            app.GraficarButton = uibutton(app.LeftPanel, 'push');
            app.GraficarButton.ButtonPushedFcn = createCallbackFcn(app, @GraficarButtonPushed, true);
            app.GraficarButton.BackgroundColor = [1 0.549 0.8275];
            app.GraficarButton.FontSize = 14;
            app.GraficarButton.FontWeight = 'bold';
            app.GraficarButton.FontColor = [1 1 1];
            app.GraficarButton.Position = [46 37 129 44];
            app.GraficarButton.Text = 'Graficar';

            % Create AmplitudLabel
            app.AmplitudLabel = uilabel(app.LeftPanel);
            app.AmplitudLabel.HorizontalAlignment = 'right';
            app.AmplitudLabel.FontWeight = 'bold';
            app.AmplitudLabel.Position = [12 231 76 22];
            app.AmplitudLabel.Text = 'Amplitud (V)';

            % Create AmplitudVEditField
            app.AmplitudVEditField = uieditfield(app.LeftPanel, 'numeric');
            app.AmplitudVEditField.Position = [96 231 100 22];

            % Create NPeriodosLabel
            app.NPeriodosLabel = uilabel(app.LeftPanel);
            app.NPeriodosLabel.HorizontalAlignment = 'right';
            app.NPeriodosLabel.FontWeight = 'bold';
            app.NPeriodosLabel.Position = [12 199 94 22];
            app.NPeriodosLabel.Text = 'Duración de Bit';

            % Create DuracindeBitEditField
            app.DuracindeBitEditField = uieditfield(app.LeftPanel, 'numeric');
            app.DuracindeBitEditField.Position = [113 198 81 22];

            % Create Knob
            app.Knob = uiknob(app.LeftPanel, 'continuous');
            app.Knob.ValueChangedFcn = createCallbackFcn(app, @KnobValueChanged, true);
            app.Knob.Position = [81 113 60 60];

            % Create BitAltoDropDownLabel
            app.BitAltoDropDownLabel = uilabel(app.LeftPanel);
            app.BitAltoDropDownLabel.HorizontalAlignment = 'right';
            app.BitAltoDropDownLabel.FontWeight = 'bold';
            app.BitAltoDropDownLabel.Position = [16 263 44 22];
            app.BitAltoDropDownLabel.Text = 'Bit Alto';

            % Create BitAltoDropDown
            app.BitAltoDropDown = uidropdown(app.LeftPanel);
            app.BitAltoDropDown.Items = {'0', '1'};
            app.BitAltoDropDown.Position = [106 263 89 22];
            app.BitAltoDropDown.Value = '0';

            % Create BitsEditFieldLabel
            app.BitsEditFieldLabel = uilabel(app.LeftPanel);
            app.BitsEditFieldLabel.HorizontalAlignment = 'right';
            app.BitsEditFieldLabel.FontWeight = 'bold';
            app.BitsEditFieldLabel.Position = [16 299 25 22];
            app.BitsEditFieldLabel.Text = 'Bits';

            % Create BitsEditField
            app.BitsEditField = uieditfield(app.LeftPanel, 'text');
            app.BitsEditField.Position = [82 299 113 22];

            % Create RightPanel
            app.RightPanel = uipanel(app.GridLayout);
            app.RightPanel.BackgroundColor = [1 1 1];
            app.RightPanel.ButtonDownFcn = createCallbackFcn(app, @BitsEditFieldValueChanged, true);
            app.RightPanel.Layout.Row = 1;
            app.RightPanel.Layout.Column = 2;
            app.RightPanel.FontWeight = 'bold';

            % Create UIAxes
            app.UIAxes = uiaxes(app.RightPanel);
            title(app.UIAxes, 'Title')
            xlabel(app.UIAxes, 'X')
            ylabel(app.UIAxes, 'Y')
            zlabel(app.UIAxes, 'Z')
            app.UIAxes.Position = [60 251 300 185];

            % Create UIAxes2
            app.UIAxes2 = uiaxes(app.RightPanel);
            title(app.UIAxes2, 'Title')
            xlabel(app.UIAxes2, 'X')
            ylabel(app.UIAxes2, 'Y')
            zlabel(app.UIAxes2, 'Z')
            app.UIAxes2.Position = [60 36 300 185];

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = CLASSWORK_2_Valentina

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
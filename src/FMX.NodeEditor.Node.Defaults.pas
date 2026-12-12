unit FMX.NodeEditor.Node.Defaults;

interface

uses
  FMX.NodeEditor.Node, FMX.NodeEditor.Types, FMX.NodeEditor.Executor.Runtime;

type
  TRerouteExecNode = class(TExecutableNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

  TRerouteDataNode = class(TExecutableNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

implementation

{ TRerouteExecNode }

constructor TRerouteExecNode.Create;
begin
  inherited;
  InitializeReroute('reroute_exec');
end;

procedure TRerouteExecNode.Execute(AContext: TNodeExecutionContext);
begin
  AContext.SelectExecOutput(GetOutput(0));
end;

procedure TRerouteExecNode.SetupPins;
begin
  ClearPins;
  AddInputPin('', TNodeValueKind.Null, True, TPinKind.Exec);
  AddOutputPin('', TNodeValueKind.Null, True, TPinKind.Exec);
end;

{ TRerouteDataNode }

constructor TRerouteDataNode.Create;
begin
  inherited;
  InitializeReroute('reroute_data');
end;

procedure TRerouteDataNode.SetupPins;
begin
  ClearPins;
  AddInputPin('', TNodeValueKind.Null, True, TPinKind.Data);
  AddOutputPin('', TNodeValueKind.Null, True, TPinKind.Data);
end;

procedure TRerouteDataNode.Execute(AContext: TNodeExecutionContext);
begin
  AContext.SetOutputValue(FOutputs[0], AContext.GetInputValue(FInputs[0]));
end;

end.


unit FMX.NodeEditor.Debugger;

interface

uses
  System.Generics.Collections, System.SyncObjs, System.Classes, System.SysUtils, System.Rtti,
  FMX.NodeEditor.Types, FMX.NodeEditor.Node, FMX.NodeEditor.Graph,
  FMX.NodeEditor.Executor.Runtime, FMX.NodeEditor.Debug.Intf;

type
  TExecutionStackFrame = class
  public
    Node: TCustomNode;
    NodeTitle: string;
    NodeType: string;
    Depth: Integer;
    constructor Create(ANode: TCustomNode; ADepth: Integer);
  end;

  TBreakpoint = class
  public
    Node: TCustomNode;
    Pin: TNodePin;
    Enabled: Boolean;
    HitCount: Integer;
    Condition: string;
    constructor Create(ANode: TCustomNode; APin: TNodePin = nil);
  end;

  TWatchItem = class
  public
    Expression: string;
    LastValue: TValue;
    HasValue: Boolean;
    constructor Create(const AExpression: string);
  end;

  TExecutionTraceEntry = class
  public
    Step: Integer;
    Node: TCustomNode;
    Pin: TNodePin;
    NodeTitle: string;
    NodeType: string;
    PinName: string;
    EventKind: string;
    Timestamp: TDateTime;
    constructor Create(AStep: Integer; const AEventKind: string; ANode: TCustomNode; APin: TNodePin = nil);
  end;

  TDebuggerBreakpointEvent = procedure(BP: TBreakpoint; Context: INodeExecutionContext) of object;

  TGraphDebugger = class(TNoRefCountObject, IGraphDebugger)
  private
    FGraph: TNodeGraph;
    FBreakpoints: TObjectList<TBreakpoint>;
    FExecutionStack: TObjectList<TExecutionStackFrame>;
    FWatches: TObjectList<TWatchItem>;
    FTrace: TObjectList<TExecutionTraceEntry>;

    FResumeEvent: TEvent;
    FControlLock: TCriticalSection;
    FPausedDepth: Integer;
    FIsPaused: Boolean;
    FStepMode: TDebugStepMode;
    FStepDepth: Integer;
    FPauseRequested: Boolean;

    FTraceEnabled: Boolean;
    FMaxTraceEntries: Integer;

    FOnBreakpointHit: TDebuggerBreakpointEvent;
    FOnPaused: TDebuggerPauseEvent;

    function FindBreakpoint(ANode: TCustomNode; APin: TNodePin = nil): TBreakpoint;
    function EvaluateCondition(BP: TBreakpoint; AContext: INodeExecutionContext): Boolean;
    procedure UpdateWatches(AContext: INodeExecutionContext);
    procedure TrimTrace;
  public
    constructor Create(AGraph: TNodeGraph);
    destructor Destroy; override;

    procedure ResetSession;

    { Breakpoints }
    procedure AddBreakpoint(ANode: TCustomNode; APin: TNodePin = nil; const ACondition: string = '');
    procedure RemoveBreakpoint(ANode: TCustomNode; APin: TNodePin = nil);
    function HasBreakpoint(ANode: TCustomNode; APin: TNodePin = nil): Boolean;
    function HasNodeBreakpoint(ANode: TCustomNode): Boolean;
    procedure ClearAllBreakpoints;
    procedure RemoveInvalidBreakpoints;
    procedure ForgetPin(APin: TNodePin);

    { Watches }
    procedure AddWatch(const Expression: string);
    procedure RemoveWatch(const Expression: string);
    procedure ClearWatches;
    property Watches: TObjectList<TWatchItem> read FWatches;

    { Trace }
    procedure AddTraceEntry(const AEventKind: string; ANode: TCustomNode; APin: TNodePin = nil; const AContext: INodeExecutionContext = nil);
    property Trace: TObjectList<TExecutionTraceEntry> read FTrace;
    property TraceEnabled: Boolean read FTraceEnabled write FTraceEnabled;
    property MaxTraceEntries: Integer read FMaxTraceEntries write FMaxTraceEntries;

    { Execution stack }
    procedure PushNode(ANode: TCustomNode);
    procedure PopNode(ANode: TCustomNode = nil);
    procedure ClearExecutionStack;
    property ExecutionStack: TObjectList<TExecutionStackFrame> read FExecutionStack;

    { Execution control }
    procedure Pause;
    procedure &Continue;
    procedure StepOver;
    procedure StepInto;

    function CheckPause(ANode: TCustomNode; APin: TNodePin = nil; const AContext: INodeExecutionContext = nil): Boolean;

    property IsPaused: Boolean read FIsPaused;
    property StepMode: TDebugStepMode read FStepMode;
    property PauseRequested: Boolean read FPauseRequested;

    property OnBreakpointHit: TDebuggerBreakpointEvent read FOnBreakpointHit write FOnBreakpointHit;
    property OnPaused: TDebuggerPauseEvent read FOnPaused write FOnPaused;
  end;

const
  sGreaterOrEqual = '>=';
  sLessOrEqual = '<=';
  sEqual = '==';
  sNotEqual = '!=';
  sGreater = '>';
  sLess = '<';
  // ['==', '!=', '>', '<', '>=', '<=']
  CondList: array of string = [sEqual, sNotEqual, sGreater, sLess, sGreaterOrEqual, sLessOrEqual];

implementation

uses
  System.StrUtils;

function TryExtractOperator(const S: string; out AOperator: string): Boolean;
begin
  Result := True;
  if Pos(sEqual, S) > 0 then
    AOperator := sEqual
  else if Pos(sNotEqual, S) > 0 then
    AOperator := sNotEqual
  else if Pos(sGreaterOrEqual, S) > 0 then
    AOperator := sGreaterOrEqual
  else if Pos(sLessOrEqual, S) > 0 then
    AOperator := sLessOrEqual
  else if Pos(sGreater, S) > 0 then
    AOperator := sGreater
  else if Pos(sLess, S) > 0 then
    AOperator := sLess
  else
    Result := False;
end;

{ TExecutionStackFrame }

constructor TExecutionStackFrame.Create(ANode: TCustomNode; ADepth: Integer);
begin
  inherited Create;
  Node := ANode;
  if ANode <> nil then
  begin
    NodeTitle := ANode.Title;
    NodeType := ANode.NodeType;
  end
  else
  begin
    NodeTitle := '';
    NodeType := '';
  end;
  Depth := ADepth;
end;

{ TBreakpoint }

constructor TBreakpoint.Create(ANode: TCustomNode; APin: TNodePin);
begin
  inherited Create;
  Node := ANode;
  Pin := APin;
  Enabled := True;
  HitCount := 0;
  Condition := '';
end;

{ TWatchItem }

constructor TWatchItem.Create(const AExpression: string);
begin
  inherited Create;
  Expression := AExpression;
  LastValue := Default(TValue);
  HasValue := False;
end;

{ TExecutionTraceEntry }

constructor TExecutionTraceEntry.Create(AStep: Integer; const AEventKind: string; ANode: TCustomNode; APin: TNodePin);
begin
  inherited Create;
  Step := AStep;
  EventKind := AEventKind;
  Node := ANode;
  Pin := APin;

  if ANode <> nil then
  begin
    NodeTitle := ANode.Title;
    NodeType := ANode.NodeType;
  end
  else
  begin
    NodeTitle := '';
    NodeType := '';
  end;

  PinName := if APin <> nil then APin.Name else '';

  Timestamp := Now;
end;

{ TGraphDebugger }

constructor TGraphDebugger.Create(AGraph: TNodeGraph);
begin
  inherited Create;
  FGraph := AGraph;
  FControlLock := TCriticalSection.Create;
  FResumeEvent := TEvent.Create(nil, True, True, '');
  FBreakpoints := TObjectList<TBreakpoint>.Create(True);
  FExecutionStack := TObjectList<TExecutionStackFrame>.Create(True);
  FWatches := TObjectList<TWatchItem>.Create(True);
  FTrace := TObjectList<TExecutionTraceEntry>.Create(True);

  FIsPaused := False;
  FPauseRequested := False;
  FStepMode := TDebugStepMode.None;

  FTraceEnabled := True;
  FMaxTraceEntries := 1000;
end;

destructor TGraphDebugger.Destroy;
begin
  FResumeEvent.Free;
  FControlLock.Free;
  FTrace.Free;
  FWatches.Free;
  FExecutionStack.Free;
  FBreakpoints.Free;
  inherited Destroy;
end;

procedure TGraphDebugger.ResetSession;
begin
  FControlLock.Enter;
  try
    FIsPaused := False;
    FPauseRequested := False;
    FStepMode := TDebugStepMode.None;
    FExecutionStack.Clear;
    FTrace.Clear;
    FResumeEvent.SetEvent;
    for var W in FWatches do
    begin
      W.LastValue := TValue.Empty;
      W.HasValue := False;
    end;

    for var BP in FBreakpoints do
      BP.HitCount := 0;
  finally
    FControlLock.Leave;
  end;
end;

function TGraphDebugger.FindBreakpoint(ANode: TCustomNode; APin: TNodePin): TBreakpoint;
begin
  Result := nil;
  for var BP in FBreakpoints do
    if (BP.Node = ANode) and (BP.Pin = APin) then
      Exit(BP);
end;

procedure TGraphDebugger.AddBreakpoint(ANode: TCustomNode; APin: TNodePin; const ACondition: string);
begin
  FControlLock.Enter;
  try
    if ANode = nil then
      Exit;

    var BP := FindBreakpoint(ANode, APin);
    if (BP <> nil) and (BP.Pin = APin) then
    begin
      BP.Condition := ACondition;
      Exit;
    end;

    BP := TBreakpoint.Create(ANode, APin);
    BP.Condition := ACondition;
    FBreakpoints.Add(BP);
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.RemoveBreakpoint(ANode: TCustomNode; APin: TNodePin);
begin
  FControlLock.Enter;
  try
    for var i := FBreakpoints.Count - 1 downto 0 do
    begin
      var BP := FBreakpoints[i];
      if (BP.Node = ANode) and (BP.Pin = APin) then
        FBreakpoints.Delete(i);
    end;
  finally
    FControlLock.Leave;
  end;
end;

function TGraphDebugger.HasBreakpoint(ANode: TCustomNode; APin: TNodePin): Boolean;
begin
  FControlLock.Enter;
  try
    Result := FindBreakpoint(ANode, APin) <> nil;
  finally
    FControlLock.Leave;
  end;
end;

function TGraphDebugger.HasNodeBreakpoint(ANode: TCustomNode): Boolean;
begin
  FControlLock.Enter;
  try
    Result := False;
    for var BP in FBreakpoints do
      if (BP.Node = ANode) and BP.Enabled then
        Exit(True);
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.ClearAllBreakpoints;
begin
  FControlLock.Enter;
  try
    FBreakpoints.Clear;
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.RemoveInvalidBreakpoints;
begin
  FControlLock.Enter;
  try
    for var I := FBreakpoints.Count - 1 downto 0 do
    begin
      var BP := FBreakpoints[I];
      if not FGraph.Nodes.Contains(BP.Node) then
      begin
        FBreakpoints.Delete(I);
        Continue;
      end;
      if BP.Pin <> nil then
      begin
        var Found := False;
        for var J := 0 to BP.Node.InputCount - 1 do
          Found := Found or (BP.Node.GetInput(J) = BP.Pin);
        for var J := 0 to BP.Node.OutputCount - 1 do
          Found := Found or (BP.Node.GetOutput(J) = BP.Pin);
        if not Found then
          FBreakpoints.Delete(I);
      end;
    end;
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.ForgetPin(APin: TNodePin);
begin
  RemoveBreakpoint(APin.OwnerNode, APin);
  FControlLock.Enter;
  try
    for var Entry in FTrace do
      if Entry.Pin = APin then
        Entry.Pin := nil;
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.AddWatch(const Expression: string);
begin
  if Expression.Trim.IsEmpty then
    Exit;
  FWatches.Add(TWatchItem.Create(Expression));
end;

procedure TGraphDebugger.RemoveWatch(const Expression: string);
begin
  for var i := FWatches.Count - 1 downto 0 do
    if SameText(FWatches[i].Expression, Expression) then
      FWatches.Delete(i);
end;

procedure TGraphDebugger.ClearWatches;
begin
  FWatches.Clear;
end;

procedure TGraphDebugger.TrimTrace;
begin
  while (FTrace.Count > 0) and (FTrace.Count > FMaxTraceEntries) do
    FTrace.Delete(0);
end;

procedure TGraphDebugger.AddTraceEntry(const AEventKind: string; ANode: TCustomNode; APin: TNodePin; const AContext: INodeExecutionContext);
begin
  if not FTraceEnabled then
    Exit;

  var StepNo := if AContext <> nil then AContext.StepCounter else FTrace.Count + 1;
  FTrace.Add(TExecutionTraceEntry.Create(StepNo, AEventKind, ANode, APin));
  TrimTrace;

  if AContext <> nil then
    UpdateWatches(AContext);
end;

procedure TGraphDebugger.PushNode(ANode: TCustomNode);
begin
  if ANode = nil then
    Exit;
  FExecutionStack.Add(TExecutionStackFrame.Create(ANode, FExecutionStack.Count));
end;

procedure TGraphDebugger.PopNode(ANode: TCustomNode);
begin
  if FExecutionStack.Count = 0 then
    Exit;

  var Last := FExecutionStack[FExecutionStack.Count - 1];
  if (ANode = nil) or (Last.Node = ANode) then
    FExecutionStack.Delete(FExecutionStack.Count - 1);
end;

procedure TGraphDebugger.ClearExecutionStack;
begin
  FExecutionStack.Clear;
end;

procedure TGraphDebugger.Pause;
begin
  FControlLock.Enter;
  try
    FPauseRequested := True;
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.Continue;
begin
  FControlLock.Enter;
  try
    FPauseRequested := False;
    FIsPaused := False;
    FStepMode := TDebugStepMode.None;
    FResumeEvent.SetEvent;
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.StepOver;
begin
  FControlLock.Enter;
  try
    FPauseRequested := False;
    FIsPaused := False;
    FStepMode := TDebugStepMode.StepOver;
    FStepDepth := FPausedDepth;
    FResumeEvent.SetEvent;
  finally
    FControlLock.Leave;
  end;
end;

procedure TGraphDebugger.StepInto;
begin
  FControlLock.Enter;
  try
    FPauseRequested := False;
    FIsPaused := False;
    FStepMode := TDebugStepMode.StepInto;
    FResumeEvent.SetEvent;
  finally
    FControlLock.Leave;
  end;
end;

function TGraphDebugger.EvaluateCondition(BP: TBreakpoint; AContext: INodeExecutionContext): Boolean;
begin
  Result := True;
  if (BP = nil) or BP.Condition.Trim.IsEmpty then
    Exit;

  if AContext = nil then
    Exit(False);

  var Cond := BP.Condition.Trim;

  if Cond.StartsWith('HitCount') then
  begin
    if Pos(sGreaterOrEqual, Cond) > 0 then
      Exit(BP.HitCount >= StrToIntDef(Trim(Copy(Cond, Pos(sGreaterOrEqual, Cond) + 2, MaxInt)), 0));
    if Pos(sLessOrEqual, Cond) > 0 then
      Exit(BP.HitCount <= StrToIntDef(Trim(Copy(Cond, Pos(sLessOrEqual, Cond) + 2, MaxInt)), 0));
    if Pos(sEqual, Cond) > 0 then
      Exit(BP.HitCount = StrToIntDef(Trim(Copy(Cond, Pos(sEqual, Cond) + 2, MaxInt)), 0));
    if Pos(sNotEqual, Cond) > 0 then
      Exit(BP.HitCount <> StrToIntDef(Trim(Copy(Cond, Pos(sNotEqual, Cond) + 2, MaxInt)), 0));
    if Pos(sGreater, Cond) > 0 then
      Exit(BP.HitCount > StrToIntDef(Trim(Copy(Cond, Pos(sGreater, Cond) + 1, MaxInt)), 0));
    if Pos(sLess, Cond) > 0 then
      Exit(BP.HitCount < StrToIntDef(Trim(Copy(Cond, Pos(sLess, Cond) + 1, MaxInt)), 0));
    Exit(True);
  end;

  var Op: string;
  if not TryExtractOperator(Cond, Op) then
    Exit(True);

  var P := Pos(Op, Cond);
  if P <= 0 then
    Exit(True);

  var VarName := Trim(Copy(Cond, 1, P - 1));
  var ValueStr := Trim(Copy(Cond, P + Length(Op), MaxInt));

  var ActualValue := AContext.GetVariableValue(VarName);
  var ExpectedFloat: Double;

  if TryStrToFloat(ValueStr, ExpectedFloat, FormatSettings) then
  begin
    var ActualFloat := NodeValueToFloatDef(ActualValue, 0.0);
    case IndexStr(Op, CondList) of
      0:
        Result := Abs(ActualFloat - ExpectedFloat) <= 1e-12;
      1:
        Result := Abs(ActualFloat - ExpectedFloat) > 1e-12;
      2:
        Result := ActualFloat > ExpectedFloat;
      3:
        Result := ActualFloat < ExpectedFloat;
      4:
        Result := ActualFloat >= ExpectedFloat;
      5:
        Result := ActualFloat <= ExpectedFloat;
    else
      Result := True;
    end;
    Exit;
  end;

  var ActualStr := NodeValueToStringDef(ActualValue, '');
  var ExpectedStr := ValueStr;

  case IndexStr(Op, CondList) of
    0:
      Result := SameText(ActualStr, ExpectedStr);
    1:
      Result := not SameText(ActualStr, ExpectedStr);
    2:
      Result := CompareText(ActualStr, ExpectedStr) > 0;
    3:
      Result := CompareText(ActualStr, ExpectedStr) < 0;
    4:
      Result := CompareText(ActualStr, ExpectedStr) >= 0;
    5:
      Result := CompareText(ActualStr, ExpectedStr) <= 0;
  else
    Result := True;
  end;
end;

procedure TGraphDebugger.UpdateWatches(AContext: INodeExecutionContext);
begin
  if (AContext = nil) or (FWatches.Count = 0) then
    Exit;

  for var W in FWatches do
  begin
    var V := AContext.GetVariableValue(W.Expression);
    W.LastValue := V;
    W.HasValue := not V.IsEmpty;
  end;
end;

function TGraphDebugger.CheckPause(ANode: TCustomNode; APin: TNodePin; const AContext: INodeExecutionContext): Boolean;
begin
  CheckThreadStopped;
  Result := False;
  if ANode = nil then
    Exit;

  AddTraceEntry('visit', ANode, APin, AContext);
  var HitBreakpoint: TBreakpoint := nil;
  FControlLock.Enter;
  try
    if (APin = nil) and FPauseRequested then
    begin
      FPauseRequested := False;
      Result := True;
    end;

    var BP := FindBreakpoint(ANode, APin);
    if (BP <> nil) and BP.Enabled then
    begin
      Inc(BP.HitCount);
      if EvaluateCondition(BP, AContext) then
      begin
        Result := True;
        HitBreakpoint := BP;
      end;
    end;

    if (APin = nil) and not Result then
      case FStepMode of
        TDebugStepMode.StepInto: Result := True;
        TDebugStepMode.StepOver: Result := FExecutionStack.Count <= FStepDepth;
      end;

    if Result then
    begin
      FStepMode := TDebugStepMode.None;
      FPausedDepth := FExecutionStack.Count;
      if (APin <> nil) and (FPausedDepth > 0) and
        (FExecutionStack[FPausedDepth - 1].Node = ANode) then
        Dec(FPausedDepth);
      FIsPaused := True;
      // Arm the wait before publishing the pause or accepting a resume command.
      FResumeEvent.ResetEvent;
    end;
  finally
    FControlLock.Leave;
  end;

  if Result then
  begin
    UpdateWatches(AContext);
    if (HitBreakpoint <> nil) and Assigned(FOnBreakpointHit) then
      FOnBreakpointHit(HitBreakpoint, AContext);
    if Assigned(FOnPaused) then
    begin
      FOnPaused(ANode, APin, AContext);
      while FResumeEvent.WaitFor(50) <> wrSignaled do
        CheckThreadStopped;
      CheckThreadStopped;
      Result := False;
    end;
  end;
end;

end.
